from pathlib import Path
import re
p=Path("panel.conf")
s=p.read_text() if p.exists() else Path("/etc/xdg/lxqt/panel.conf").read_text()
if "[panel1]" not in s:
    raise SystemExit("Expected the Polaris panel1 configuration")
if "[quicklaunch2]" not in s:
    s+="\n[quicklaunch2]\ntype=quicklaunch\napps\\size=1\napps\\1\\desktop=/usr/share/applications/lxqt-leave.desktop\n"

def update(group,fields):
 global s
 section=re.search(r"(?ms)^\["+group+r"\]\n.*?(?=^\[|\Z)",s)
 if not section:
  s=s.rstrip()+f"\n\n[{group}]\ntype={group}\n"
  return update(group, fields)
 lines=section.group().strip().splitlines()
 keep=[l for l in lines if l.split("=")[0] not in fields and not (group=="quicklaunch" and l.startswith("apps"))]
 s=s[:section.start()]+"\n".join(keep+[k+"="+v for k,v in fields.items()])+"\n\n"+s[section.end():]
update("panel1",dict(panelSize="64",iconSize="32",plugins="mainmenu, quicklaunch, taskbar, tray, statusnotifier, mount, volume, worldclock, quicklaunch2"))
apps={"apps\\size":"4"}
for j,n in enumerate([0,1,3,11],1):
 apps[f"apps\\{j}\\desktop"]=str(Path.home()/f".local/share/applications/aurora-lx-{n}.desktop")
update("quicklaunch",apps)
update("taskbar",dict(buttonStyle="Icon"))
update("mainmenu",dict(icon=str(Path.home()/".local/share/aurora-navy/14.png")))
p.with_suffix(".new").write_text(s)
p.with_suffix(".new").replace(p)
