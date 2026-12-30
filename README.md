# Aurora OS 1.0 Polaris

Aurora is a Debian 13 desktop for exploring operating systems. Use its C++ and Qt interface to inspect Linux processes, edit files and compare scheduling and memory algorithms in a simulator.

**Moosa Shahid Raja, Fatima Batool and Manahil**

[Download installer](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.0.0) · [Installation guide](INSTALL.md) · [Project proposal](Aurora%20Proposal.pdf) · [Build the ISO](distribution/BUILD.md)

## Aurora Navy 1.2

[Download the desktop update](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.2.0-navy) · [Setup and offline AI](navy/README.md)

Install Polaris 1.0 first, then apply Navy inside your VM. Launch individual apps, Security Lab, Aurora AI and pets directly from LXQt. The taskbar pins Files, Terminal, Editor and Security Lab.

![Navy desktop in VirtualBox](navy/desktop.png)

**Aurora Security Lab** adds live process inspection, two incident replay exercises and an evidence tutor. Navy includes the lab. See the [Security Lab exercises](SECURITY-LAB.md).

## 1. Install or run Aurora

Sign in with a GitHub account that has access to [Moosa0320/Aurora-OS](https://github.com/Moosa0320/Aurora-OS). **Code → Download ZIP** gives you the source code. The bootable installer is under [Releases → v1.0.0 → Assets](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.0.0).

Use an x86-64 computer with virtualization enabled. Allow 10 GB for the downloads and assembled ISO on a filesystem that supports files over 4 GB. The new virtual disk can grow to 32 GiB. Set aside 3–4 GiB RAM for the guest.

### Windows and Oracle VirtualBox

1. Install [VirtualBox](https://www.virtualbox.org/wiki/Downloads). Make a new folder for Aurora on a drive with enough space.
2. Download **all 17 parts** from `.iso.001` through `.iso.017`, **Join-Aurora-ISO.cmd** and **Aurora-Polaris-VM-Kit.zip** into that folder. Keep their original filenames. If you already have GitHub CLI, run `gh auth login` once and double-click **Download-Aurora.cmd** instead. It downloads those files into **Polaris-download** beside the script.
3. Run **Join-Aurora-ISO.cmd** in the folder containing the parts. Wait for **Verified ISO ready**. The script checks SHA-256 before creating `Aurora-Polaris-1.0-amd64.iso`. If interrupted, move the incomplete `.partial` file aside and retry. Replace any incomplete numbered part before retrying.
4. Extract the VM kit so **Create Aurora VM.cmd** sits in the same folder as the assembled ISO. Run it once, check the new VM location and press **Y**. Keep this folder in place because it will contain the virtual disk.
5. Choose **Try** for a temporary session or **Install Aurora OS 1.0** to keep files. In the installer, select only the **new empty 32 GiB virtual disk**. Erase disk destroys all data on the selected disk. Create your own username and password and leave automatic login off.
6. After installation, shut down the guest. In VirtualBox open **Settings → Storage**, select the optical drive and remove the ISO. Keep the virtual disk attached. Start **Aurora OS 1.0 Polaris** and sign in. For future sessions, start this same VM.

To check persistence, save a file in Aurora Editor, restart the VM and reopen it. If the boot menu offers installation again, check that the virtual DVD is empty.

### VMware Workstation

Use the same verified ISO. Extract the kit in a fresh folder beside it and open **Aurora-Polaris.vmx** with **Aurora-Blank.vmdk** in place. Power on, install as above, then disconnect the virtual CD/DVD before booting from disk. Never extract the blank disk over a working VM.

### Linux hosts

Download the numbered parts and the companion SHA-256 file into an empty folder. Run these commands there. Continue only if verification reports **OK**.

```bash
set -C
cat Aurora-Polaris-1.0-amd64.iso.[0-9][0-9][0-9] > Aurora-Polaris-1.0-amd64.iso && sha256sum -c Aurora-Polaris-1.0-amd64.sha256
```

Follow the [manual VM settings and troubleshooting guide](https://github.com/Moosa0320/Aurora-OS/blob/main/INSTALL.md). VirtualBox BIOS installation, password login and persistence have been tested. VMware and UEFI remain unverified.

### Run the desktop from source on Ubuntu 24.04

Extract the current **Code → Download ZIP** archive. Open a terminal in the folder containing CMakeLists.txt in a graphical Ubuntu session. The first command installs dependencies using sudo, builds the application and runs tests. The second starts the desktop preview. Choose **Guest** and **Enter desktop**.

```bash
bash install-ubuntu.sh
bash launch.sh
```

The preview runs as an application inside Ubuntu. For a full Linux installation with its own boot menu and login, follow the VM instructions above. The Windows preview shortcuts depend on the original developer’s WSL configuration.

**Manual build with dependencies installed**

```bash
cmake -S . -B build/linux
cmake --build build/linux -j2
ctest --test-dir build/linux --output-on-failure
./build/linux/nova
```

## 2. Desktop controls

The shared profile controls described below apply to the standalone development preview only. In Polaris the Linux username appears instead.

- Double-click a desktop shortcut or click any dock icon. Open several panels to compare applications.
- Drag a title bar to move a panel. Drag its lower-right corner to resize. Double-click the title bar to toggle maximize. The minus button hides a panel. Click its dock icon to restore it.
- The × button unloads an app. Save drawings first. Editor requires you to save or discard unsaved text before it closes.
- Right-click the wallpaper for a new file, wallpaper settings or Hide windows. The top-right menu switches profiles, restarts the desktop or exits. These actions affect Aurora OS only.
- Settings includes three wallpapers, light and dark windows, startup sound and local profile labels. Profiles share all files, settings and running apps. They provide no password protection or Linux user isolation.

## 3. Application guide

| Application | What to do |
| --- | --- |
| Files | Browse ~/Aurora on Polaris or ~/NovaOS in the preview. Enter a folder name and select Open / create. Leave the field empty to return home. Select a file for open, copy, rename, Trash or restore. |
| Editor | Name a new file, enter UTF-8 text and save. Changing the name creates another file. Save and discard apply to the current document. |
| Terminal | Run a one-line command such as uname -a, pwd or ls -l. Each submission creates a new non-interactive /bin/sh in the current workspace. |
| Monitor | Read aggregate CPU load, estimated memory use, process count, PID and name. Filter by name or PID. Samples refresh every two seconds. |
| OS Lab | Select one of six tabs, change the parameters, then click Run. Reset restores the example. Replay reveals the result in order where applicable. |
| Processes | Start the child, send a Ping, pause and resume it, then stop it. Run the two workers to see a four-slot queue fill and drain. |
| Calculator | Use arithmetic, square root, square, natural logarithm, sine and cosine. Angles use radians. Operations evaluate left to right. |
| Paint | Choose a pen color and width. White acts as an eraser. Save PNG writes a timestamped image into the current workspace. Save before clearing or closing. |
| Media | Open a local image, song or video using the file dialog. Play, pause, seek and adjust volume. Playback depends on installed codecs. |
| Games | Play local two-player Tic-Tac-Toe, reveal safe squares in Minesweeper or start Snake and use arrow keys. Reset starts a new round. |
| Settings | Add or remove a profile label, change appearance and toggle the startup chime. Guest remains available. |

### Files and permissions

Workspace folders are one level deep. Names allow letters, digits, underscores and dashes, up to 40 characters, starting with a letter or digit. Files allow additional spaces and dots, up to 100 characters. Editor supports UTF-8 text up to 1 MiB. The file browser excludes symbolic links. Collisions block creating, renaming, copying and restoring over an existing destination. Each workspace has a .Trash directory. Restore a file before trying to move another file with the same name into Trash.

Select a .txt file owned by the Linux user. Under Owner write access choose Disable. In Terminal run `ls -l` to inspect the owner permission bits. Attempt to change and save the file. The save should fail. Enable owner write again and retry. This permission controls writing the file. Directory permissions separately govern rename and removal.

### Terminal scope

Commands run with the Linux user's real permissions, including access to mounted Windows files when available. Review commands before running them. The file browser's workspace limits do not restrict the shell. Each call starts fresh, so use a single command such as `cd /tmp && pwd` for a temporary directory change. Stop shell targets the direct shell process. Descendants may continue. Interactive terminal programs and persistent shell sessions are outside this version.

## 4. Operating systems experiments

### CPU scheduling

Enter four arrivals, four CPU bursts and four priorities. Arrival and priority values range from 0 to 30 and 0 to 20 respectively. Bursts range from 1 to 20 ticks. Lower priority numbers are served first. The model assumes one CPU, zero switching overhead, no I/O and numeric job order for simultaneous ties. SJF and Priority are non-preemptive. Round Robin admits arrivals at a quantum boundary before requeuing the unfinished job.

| Job | Burst | FCFS finish | RR finish | FCFS wait | RR wait |
| --- | ---: | ---: | ---: | ---: | ---: |
| P1 | 6 | 6 | 15 | 0 | 9 |
| P2 | 3 | 9 | 11 | 6 | 8 |
| P3 | 5 | 14 | 16 | 9 | 11 |
| P4 | 2 | 16 | 8 | 14 | 6 |

For arrivals at zero, switch from FCFS to Round Robin with quantum 2. Each block is a dispatch. The number beneath it is its starting tick. Waiting time equals finish minus arrival minus burst. Mean waiting time rises from 7.25 to 8.50 ticks, while P4 first runs at tick 6 instead of 14. Discuss why a faster first response and a lower average wait can favor different policies.

### Other lab tabs

| Tab | Model and expected observation |
| --- | --- |
| Paging | Compare FIFO, LRU and Optimal with the default references and three frames. Expect 10, 9 and 7 faults. Orange means a fault and green means a hit. Each column shows the resulting frame contents. |
| Disk | Compare FCFS, SSTF, SCAN and C-SCAN. The default head starts at 53 and the disk spans 0–199. The scan policies move upward first and count wrap travel. Expected totals are 640, 236, 331 and 382 cylinders. Replay animates the head. |
| Banker | Use two resource types per row. Separate processes by commas and values by spaces. The program searches for a sequence whose remaining needs fit available resources and releases each finished allocation. An unsafe state alone does not prove current deadlock. |
| Deadlock | Each of four jobs can wait for one other job. Zero means no wait. The default 2 3 1 0 creates a cycle among P1, P2 and P3. Change it to 2 3 0 0 to break the cycle. This assumes single-instance resources. |
| Memory | Compare First fit, Best fit and Worst fit. Each request reduces the selected free block. No compaction or deallocation occurs. Unallocated jobs appear as Fail. |

### IPC and synchronization

Start a helper, then ping it. The helper increments a counter in a shared memory segment protected by a lock and echoes a response through a pipe. Pause sends SIGSTOP. Ping again and resume with SIGCONT. Observe the delayed reply. Stop resumes the helper and closes its input so it can exit normally. Only the owned helper receives process controls.

The separate queue demo uses two C++20 jthreads. A producer attempts to insert every 180 ms. A consumer removes an item every 400 ms. Counting semaphores represent available slots and available items. A mutex protects the queue and counters. Check that produced minus consumed equals queued and stays between zero and four. Stopping joins the workers. Restarting continues the same queue.

## 5. Architecture and source map

| Component | Responsibilities |
| --- | --- |
| main.cpp | Qt application entry point, Linux service interface, asynchronous monitoring, QProcess child and shell, shared memory, thread synchronization, file operations and service checks |
| core.hpp and test.cpp | Portable memory parser and reference scheduling implementation for regression checks |
| Desktop.qml | Window stacking, app loaders, startup, profile selection, dock, notification and desktop state |
| Lab.qml and Algorithms.js | Editable simulation controls, timeline, graphs and policy calculations executed in Qt's JavaScript engine |
| Files.qml, Editor.qml, Terminal.qml, Monitor.qml, Workers.qml | Interfaces to C++ services through the backend context object |
| Calculator.qml, Paint.qml, Media.qml, Games.qml, Preferences.qml | Local utilities, multimedia, games and preferences |
| CMakeLists.txt | Builds the C++20 executable and embeds QML, JavaScript and the original startup sound as Qt resources |
| launch.sh and Aurora Desktop.cmd | Linux build and launch, plus a Windows WSL entry point |

Monitor runs its procfs scan using QtConcurrent. A future watcher delivers finished results to the GUI. CPU usage comes from consecutive /proc/stat samples with idle and I/O wait excluded from busy time. Memory is (MemTotal − MemAvailable) / 1024 MiB from /proc/meminfo. Process names come from readable /proc/PID/comm files. Processes can exit during sampling. Under WSL these counters describe Linux. The desktop runs as one GUI process with a separate helper and command processes when requested.

Settings use Qt's platform preferences store. Editor uses QSaveFile for atomic updates after checking that the original contents have not changed. File checks are intended for a personal teaching workspace. They do not provide an adversarial security boundary.

## 6. Testing and presentation

```bash
ctest --test-dir ~/nova-build --output-on-failure
bash launch.sh --check
node tests.cjs
```

The last command needs Node.js and can run from Windows. It checks scheduling, arrivals, invalid input, paging, disk movement and safe and unsafe Banker cases. Node is unnecessary for the application.

The core test checks memory parsing and reference scheduling. The desktop test loads all eleven apps, cycles through lab tabs, exercises calculator arithmetic and game outcomes, then renders desktop.png. The services test uses temporary files for save, copy, rename, permissions, trash, restore and folder checks. It also tests the live process report, shell output, IPC, shared counter and queue invariants. Automated checks do not validate every mouse gesture, codec or audio device.

**Suggested five-minute demonstration**

1. Start Aurora OS and open Monitor alongside Terminal. Run `uname -a` and `free -m`. Explain the scope of the Linux counters.
2. Create a text file, change its write permission, then restore access. Move it to Trash and recover it.
3. Pause a child and send a message. Resume it and point out the shared counter. Start the bounded queue and explain why the producer waits.
4. Compare the default FCFS and Round Robin timelines. Explain P4's first response and average waiting time.
5. Replay disk movement and remove the default wait cycle. End by distinguishing simulated policies from live operating system services.

## 7. Troubleshooting and limits

- If Windows reports a missing distribution, use `wsl -l -v` to verify NovaOS-Dev. On another machine install the packages in an Ubuntu graphical session instead.
- If Qt cannot connect to a display, check WSLg or the Linux desktop session. For driver issues try `QT_QUICK_BACKEND=software bash launch.sh`.
- If an app reports a missing QML module, check the package list in install-ubuntu.sh. If media fails, try a local PNG or WAV first.
- If changes do not appear after moving a checkout, manually rebuild in a fresh build directory with the commands in section 1.
- The standalone development preview is an educational desktop application. The preview does not install a bootloader, create real Linux users through the profile chooser, manage unrelated desktop windows or replace the kernel. In WSL, exit and restart control only the application. Exiting the live environment powers off the virtual PC.



## 8. Distribution build

The distribution/ folder includes the installer configuration, original Qt artwork, Plymouth theme, live boot menus, build scripts and VirtualBox test captures. See [distribution build notes](distribution/BUILD.md). In an installed session the Editor workspace is ~/Aurora. The ~/NovaOS paths and shared Guest labels in the preview instructions apply only to the standalone development version. Linux system settings replace profile selection in the installed version.
