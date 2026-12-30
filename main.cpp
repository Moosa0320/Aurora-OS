#include "core.hpp"
#include "SecurityLabBackend.hpp"
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTimer>
#include <QTemporaryDir>
#include <QSharedMemory>
#include <QUuid>
#include <cstring>
#include <QDir>
#include <QProcess>
#include <QSaveFile>
#include <QStandardPaths>
#include <QRegularExpression>
#include <QFutureWatcher>
#include <QtConcurrent>
#include <QQuickWindow>
#include <fstream>
#include <semaphore>
#include <mutex>
#include <thread>
#include <deque>
#include <csignal>
#include <unistd.h>
#include <pwd.h>

QString snapshot() {
    static unsigned long long last=0,idleLast=0;
    unsigned long long user=0,nice=0,sys=0,idle=0,io=0,irq=0,soft=0,stolen=0;
    std::string key;
    std::ifstream("/proc/stat")>>key>>user>>nice>>sys>>idle>>io>>irq>>soft>>stolen;
    auto total=user+nice+sys+idle+io+irq+soft+stolen;
    QString cpu=last && total>last ? QString::number(100*(total-last-(idle+io-idleLast))/(total-last))+"%" : "sampling";
    last=total; idleLast=idle+io;
    std::ifstream info("/proc/meminfo");
    long ram=usedMiB(info);
    QStringList rows;
    for(auto id:QDir("/proc").entryList(QDir::Dirs|QDir::NoDotAndDotDot)) {
        if(!id.toInt()) continue;
        std::ifstream file("/proc/"+id.toStdString()+"/comm");
        std::string name;
        if(std::getline(file,name)) rows<<id.leftJustified(9)+QString::fromStdString(name);
    }
    return QString("CPU %1     •     RAM %2 MiB used     •     %3 processes\n\nPID      NAME\n").arg(cpu).arg(ram).arg(rows.size())+rows.join("\n");
}

struct SharedStats { int messages; };

static int echoChild(QString key){
    QSharedMemory memory(key);
    if(!memory.attach())return 1;
    char line[512];
    while(fgets(line,sizeof(line),stdin)){
        if(!memory.lock())return 2;
        ++static_cast<SharedStats*>(memory.data())->messages;
        memory.unlock();
        fputs(line,stdout);
        fflush(stdout);
    }
    return 0;
}

class Services : public QObject {
    Q_OBJECT
    QProcess shell, helper, inference;
    QByteArray generated;
    QString aiFolder = QDir::homePath() + "/.local/share/aurora-lx";
    QSharedMemory memory{"nova-"+QUuid::createUuid().toString(QUuid::Id128)};
    QFutureWatcher<QString> watcher;
    QTimer poll;
    const QString baseDir=QDir::homePath()+(qEnvironmentVariableIsSet("AURORA_SESSION")?"/Aurora":"/NovaOS");
    QString root=baseDir;
    std::mutex mutex;
    std::counting_semaphore<4> freeSlots{4}, filled{0};
    std::deque<int> queue;
    std::jthread producer, consumer;
    int made=0,taken=0;
    bool running=false;
    void sample() {
        if(!watcher.isRunning()) watcher.setFuture(QtConcurrent::run(snapshot));
    }
public:
    Q_SIGNAL void aiText(QString text, bool done);
    Q_INVOKABLE bool hasAI() const {
        return QFileInfo(aiFolder+"/infer").isExecutable() && QFileInfo::exists(aiFolder+"/model.gguf");
    }
    Q_INVOKABLE void cancelAI() { inference.kill(); }
    Q_INVOKABLE void askAI(QString question) {
        if (inference.state()!=QProcess::NotRunning) return;
        generated.clear();
        question.replace("<|", "< |");
        const QString prompt = "<|im_start|>system\nYou are Aurora, a helpful Linux study assistant. Give short clear answers.<|im_end|>\n<|im_start|>user\n"
            + question.left(1200) + "<|im_end|>\n<|im_start|>assistant\n";
        inference.start(aiFolder+"/infer", {"-m",aiFolder+"/model.gguf","-n","180","input"});
        inference.write(prompt.toUtf8());
        inference.closeWriteChannel();
    }
    Services() {
        connect(&inference,&QProcess::readyReadStandardOutput,this,[this]{
            generated+=inference.readAllStandardOutput();
            emit aiText(QString::fromUtf8(generated),false);
        });
        connect(&inference,&QProcess::finished,this,[this](int code){
            generated+=inference.readAllStandardOutput();
            emit aiText(code && generated.isEmpty() ? "Generation stopped. Check the local runtime." : QString::fromUtf8(generated).trimmed(),true);
        });
        connect(&inference,&QProcess::errorOccurred,this,[this](QProcess::ProcessError err){
            if(err==QProcess::FailedToStart)emit aiText(inference.errorString(),true);
        });
        if(memory.create(sizeof(SharedStats)))std::memset(memory.data(),0,sizeof(SharedStats));
        QDir().mkpath(root+"/.Trash");
        connect(&watcher,&QFutureWatcher<QString>::finished,this,[this]{emit report(watcher.result());});
        connect(&poll,&QTimer::timeout,this,&Services::sample);
        poll.start(2000); sample();
        shell.setProcessChannelMode(QProcess::MergedChannels);
        connect(&shell,&QProcess::readyRead,this,[this]{emit output(QString::fromLocal8Bit(shell.readAll()).right(24000));});
        connect(&shell,&QProcess::finished,this,[this](int code){emit output(QString("\n[exit %1]\n").arg(code));});
        connect(&shell,&QProcess::errorOccurred,this,[this]{emit output(shell.errorString());});
        connect(&helper,&QProcess::readyReadStandardOutput,this,[this]{
            auto text=QString::fromUtf8(helper.readAllStandardOutput()).trimmed();
            emit eventLog(text+"   •   Shared count "+QString::number(messageCount()));
        });
        connect(&helper,&QProcess::finished,this,[this](int code){emit eventLog(QString("Child finished (%1)").arg(code));});
    }
    ~Services(){
        workers(false);
        for(auto p:{&helper,&shell,&inference}) if(p->state()!=QProcess::NotRunning){p->kill();p->waitForFinished(1000);}
        watcher.waitForFinished();
    }
    Q_INVOKABLE QString folder(){return root;}
    Q_INVOKABLE bool desktopSession(){return qEnvironmentVariableIsSet("AURORA_SESSION");}
    Q_INVOKABLE bool liveSession(){
        return desktopSession() && QFileInfo::exists("/run/live/medium/live/filesystem.squashfs")
            && QFileInfo::exists("/usr/bin/calamares-install-debian");
    }
    Q_INVOKABLE QString account(){
        const auto user=getpwuid(geteuid());
        return user?QString::fromLocal8Bit(user->pw_name):QString::number(geteuid());
    }
    Q_INVOKABLE bool systemApp(const QString &action){
        if(!desktopSession())return false;
        if(action=="install" && liveSession())
            return QProcess::startDetached("/usr/bin/calamares-install-debian", {});
        if(action=="logout")return QProcess::startDetached("/usr/bin/lxqt-leave",{"--logout"});
        if(action=="shutdown"||action=="reboot")
            return QProcess::startDetached("/usr/bin/systemctl",{action=="shutdown"?"poweroff":"reboot"});
        const QMap<QString,QString> apps{
            {"sound","pavucontrol-qt"},{"display","lxqt-config-monitor"},
            {"network","nm-connection-editor"},{"terminal","qterminal"},
            {"files","pcmanfm-qt"},{"settings","lxqt-config"}
        };
        return apps.contains(action) && QProcess::startDetached("/usr/bin/"+apps.value(action),{});
    }
    Q_INVOKABLE bool workspace(QString name){
        QString base=baseDir;
        if(!name.isEmpty()&&!QRegularExpression("^[A-Za-z0-9][A-Za-z0-9_-]{0,39}$").match(name).hasMatch())return false;
        auto path=name.isEmpty()?base:base+"/"+name;
        if(QFileInfo(base).isSymLink()||QFileInfo(path).isSymLink()||QFileInfo(path+"/.Trash").isSymLink())return false;
        if(!QDir().mkpath(path+"/.Trash"))return false;
        root=path;
        emit folderChanged();
        return true;
    }
    Q_INVOKABLE QStringList files(bool trash){
        QDir dir(root+(trash?"/.Trash":""));
        return dir.entryList(QDir::Files|QDir::NoSymLinks,QDir::Name);
    }
    Q_INVOKABLE QVariantMap file(QString action,QString name,QString value){
        auto fail=[](QString error){return QVariantMap{{"ok",false},{"text",error}};};
        auto valid=[](QString s){return QRegularExpression("^[A-Za-z0-9][A-Za-z0-9_. -]{0,99}$").match(s).hasMatch();};
        if(!valid(name)) return fail("Use letters, numbers, spaces, dots, underscores or dashes.");
        QString trash=root+"/.Trash/", src=(action=="restore"?trash:root+"/")+name;
        if(QFileInfo(root).isSymLink()||QFileInfo(root+"/.Trash").isSymLink()||QFileInfo(src).isSymLink()) return fail("Links are unsupported");
        QFile f(src);
        QString text;
        if(action=="lock"||action=="unlock"){
            QFileInfo info(src);
            if(!info.isFile()||info.ownerId()!=geteuid()||!src.endsWith(".txt"))return fail("Select an owned .txt file");
            auto permissions=f.permissions();
            permissions.setFlag(QFileDevice::WriteOwner,action=="unlock");
            permissions.setFlag(QFileDevice::WriteUser,action=="unlock");
            if(!f.setPermissions(permissions))return fail(f.errorString());
        } else if(action=="read"){
            if(!QFileInfo(src).isFile()||f.size()>1048576||!f.open(QIODevice::ReadOnly)) return fail("Cannot read file or larger than 1 MiB");
            auto data=f.readAll();
            text=QString::fromUtf8(data);
            if(text.toUtf8()!=data||text.contains(QChar(0))) return fail("Open only UTF-8 text");
        } else if(action=="save"||action=="create"){
            auto data=value.toUtf8();
            if(data.size()>1048576) return fail("Maximum 1 MiB");
            if(action=="create"){
                if(!f.open(QIODevice::WriteOnly|QIODevice::NewOnly)||f.write(data)!=data.size()||!f.flush()) return fail("Cannot create file. Check name and permissions.");
            } else {
                QSaveFile out(src);
                if(!f.exists()||!QFileInfo(src).isWritable()||!out.open(QIODevice::WriteOnly)||out.write(data)!=data.size()||!out.commit()) return fail("Cannot update file. Check write access.");
            }
        } else {
            if(action=="trash"||action=="restore") value=name;
            if(!valid(value)) return fail("Enter a valid destination name");
            QString dst=(action=="trash"?trash:root+"/")+value;
            if(action!="trash"&&action!="restore"&&action!="copy"&&action!="rename") return fail("Unknown action");
            if(!(action=="copy"?f.copy(dst):f.rename(dst))) return fail(f.errorString());
        }
        return {{"ok",true},{"text",text}};
    }
    Q_INVOKABLE void command(QString line){
        if(shell.state()!=QProcess::NotRunning){emit output("Command still running\n");return;}
        if(geteuid()==0){emit output("Run NovaOS as a regular user.\n");return;}
        shell.setWorkingDirectory(root);
        shell.start("/bin/sh",{"-c",line});
        shell.closeWriteChannel();
    }
    Q_INVOKABLE void stopCommand(){shell.kill();}
    int messageCount(){
        if(!memory.isAttached()||!memory.lock())return -1;
        int value=static_cast<SharedStats*>(memory.data())->messages;
        memory.unlock();return value;
    }
    Q_INVOKABLE void child(QString action){
        if(action=="Start" && helper.state()==QProcess::NotRunning){
            if(!memory.isAttached()){emit eventLog(memory.errorString());return;}
            helper.start(QCoreApplication::applicationFilePath(),{"--echo",memory.key()});
            helper.write("Child connected over two pipes\n");
        } else if(helper.state()==QProcess::Running){
            auto pid=helper.processId();
            if(pid<=0) return;
            if(action=="Ping") helper.write("Pong from PID "+QByteArray::number(pid)+"\n");
            else if(action=="Stop") {::kill(pid,SIGCONT);helper.closeWriteChannel();}
            else if(action=="Pause"||action=="Resume"){
                if(!::kill(pid,action=="Pause"?SIGSTOP:SIGCONT)) emit eventLog(action+" • "+QString::number(pid));
            }
        } else emit eventLog("Start the child first");
    }
    Q_INVOKABLE void workers(bool start){
        if(start==running) return;
        running=start;
        if(!start){
            producer.request_stop(); consumer.request_stop();
            producer.join(); consumer.join();return;
        }
        using namespace std::chrono_literals;
        producer=std::jthread([this](std::stop_token stop){
            while(!stop.stop_requested()){
                if(!freeSlots.try_acquire_for(50ms)) continue;
                {std::lock_guard lock(mutex); queue.push_back(++made);}
                filled.release();
                std::this_thread::sleep_for(180ms);
            }
        });
        consumer=std::jthread([this](std::stop_token stop){
            while(!stop.stop_requested()){
                if(!filled.try_acquire_for(50ms)) continue;
                {std::lock_guard lock(mutex); taken=queue.front();queue.pop_front();}
                freeSlots.release();
                std::this_thread::sleep_for(400ms);
            }
        });
    }
    Q_INVOKABLE QVariantList stats(){
        std::lock_guard lock(mutex);
        return {made,taken,int(queue.size())};
    }
signals:
    void folderChanged();
    void report(QString data);
    void output(QString data);
    void eventLog(QString data);
};

static int serviceTest(QGuiApplication &app){
    QTemporaryDir temp;
    if(!temp.isValid()) return 1;
    qputenv("HOME",temp.path().toUtf8());
    QString events,output,report;
    Services api;
    if(!api.folder().startsWith(temp.path())) return 2;
    auto ok=[&](QString op,QString name,QString val=""){
        return api.file(op,name,val)["ok"].toBool();
    };
    if(!ok("create","a.txt","first")||ok("create","a.txt","collision")||
       !ok("save","a.txt","second")||!ok("copy","a.txt","b.txt")||
       !ok("rename","b.txt","c.txt")||!ok("trash","c.txt")||
       !api.files(true).contains("c.txt")||!ok("restore","c.txt")||
       api.file("read","c.txt","")["text"]!="second"||ok("create","../bad")) return 3;
    if(!ok("lock","a.txt")||ok("save","a.txt","fail")||!ok("unlock","a.txt")||!ok("save","a.txt","test"))return 8;
    if(!api.workspace("Lab")||api.workspace("../bad")||!api.files(false).isEmpty()||!api.workspace(""))return 7;
    QObject::connect(&api,&Services::eventLog,&app,[&](QString s){events+=s;});
    QObject::connect(&api,&Services::output,&app,[&](QString s){output+=s;});
    QObject::connect(&api,&Services::report,&app,[&](QString s){report=s;});
    api.workers(true);
    api.command("printf nova-shell");
    api.child("Start");
    QTimer::singleShot(350,&api,[&]{api.child("Pause");api.child("Ping");});
    QTimer::singleShot(600,&api,[&]{api.child("Resume");});
    QTimer::singleShot(1100,&api,[&]{api.child("Stop");});
    QTimer::singleShot(2400,&app,&QCoreApplication::quit);
    app.exec();
    api.workers(false);
    auto s=api.stats();
    if(s[1].toInt()<1||s[0].toInt()-s[1].toInt()!=s[2].toInt()||s[2].toInt()>4)return 4;
    if(!events.contains("Pong")||!events.contains("finished (0)")||!events.contains("Resume"))return 5;
    if(!output.contains("nova-shell")||!report.contains("PID")||api.messageCount()!=2)return 6;
    return 0;
}

int main(int argc,char **argv){
    if(argc==3 && QString::fromLocal8Bit(argv[1])=="--echo"){
        QCoreApplication app(argc,argv);
        return echoChild(app.arguments().at(2));
    }
    QGuiApplication app(argc,argv);
    app.setOrganizationName("MFM");app.setApplicationName("Aurora OS");
    app.setApplicationVersion("1.0");
    if(app.arguments().contains("--services"))return serviceTest(app);
    Services backend;
    SecurityLabBackend securityLab;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("securityLab", &securityLab);
    engine.rootContext()->setContextProperty("backend",&backend);
    const QStringList arguments=app.arguments();
    const int flag=arguments.indexOf("--app");
    bool valid=false;
    int index=flag<0 ? -1 : arguments.value(flag+1).toInt(&valid);
    if(flag>=0 && (!valid || index<0 || index>12)) return 2;
    engine.rootContext()->setContextProperty("appIndexArg", index);
    engine.load(QUrl(arguments.contains("--pet") ? "qrc:/Companion.qml" : "qrc:/Desktop.qml"));
    if(engine.rootObjects().isEmpty()) return 1;
    if(app.arguments().contains("--branding")){
        auto window=qobject_cast<QQuickWindow*>(engine.rootObjects().first());
        QTimer::singleShot(500,window,[window]{ QMetaObject::invokeMethod(window,"exportBranding"); });
        QTimer::singleShot(10000,&app,[]{QCoreApplication::exit(1);});
    }
    if(app.arguments().contains("--check")){
        auto window=qobject_cast<QQuickWindow*>(engine.rootObjects().first());
        QTimer::singleShot(1100,window,[window]{
            if(window->property("phase").toInt()!=0 || !window->grabWindow().save("startup.png"))QCoreApplication::exit(2);
        });
        QTimer::singleShot(3650,window,[window]{
            if(window->property("phase").toInt()!=(window->property("nativeSession").toBool()?2:1)){QCoreApplication::exit(3);return;}
            QMetaObject::invokeMethod(window,"checkAll");
            QTimer::singleShot(1500,window,[window]{auto image=window->grabWindow(); QCoreApplication::exit(image.save("desktop.png") && window->property("passed").toBool()?0:1);});
        });
    }
    return app.exec();
}
#include "main.moc"


