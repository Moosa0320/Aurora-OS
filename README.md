# Aurora OS • Linux desktop and operating systems lab

**Project handbook · Version 1.0 Polaris · 13 December 2026**

Aurora OS brings real Linux process management and interactive OS simulations into one desktop application. A student can inspect running processes, communicate with a child process, watch threads share a queue, and compare scheduling policies without modifying the Linux scheduler. Debian 13 supplies the kernel, users, drivers and filesystem. Aurora OS manages its own application panels inside one Qt window.

![Aurora installed desktop](distribution/desktop.png)

## Download the installer

Open the [private Polaris release](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.0.0) while signed in. Expand **Assets** and download all 17 numbered files ending in `.iso.001` through `.iso.017` into one new folder. Keep the filenames unchanged. Allow 10 GB of free space for the parts and the assembled ISO, plus space for your virtual disk.

On Windows, save **Join-Aurora-ISO.cmd** in that folder and double-click it. It checks each part's size, joins the parts in order and verifies the SHA-256 checksum before naming the ISO. If interrupted, use a fresh directory or move the incomplete `.partial` file aside before retrying.

On Linux, download the companion `.sha256` file and run these commands in the download directory with no existing output ISO.

```sh
set -C
cat Aurora-Polaris-1.0-amd64.iso.[0-9][0-9][0-9] > Aurora-Polaris-1.0-amd64.iso && sha256sum -c Aurora-Polaris-1.0-amd64.sha256
```

After verification, extract **Aurora-Polaris-VM-Kit.zip** beside the ISO and follow [INSTALL.md](https://github.com/Moosa0320/Aurora-OS/blob/main/INSTALL.md). Mount only the assembled ISO.

## 1. Install Polaris

Use **Aurora-Polaris-1.0-amd64.iso** and follow [the installation guide](INSTALL.md). The previous Aurora-OS-1.0-amd64.iso was an earlier test build. Aurora-OS.iso was the RAM-only prototype. Use the new Polaris image for installations.

The desktop starts automatically inside LXQt. SDDM handles login with Linux PAM. The live session signs in automatically for installation. Leave automatic login unchecked in Calamares to require a password on your installed system. The account menu provides access to the underlying desktop, native file manager, terminal, logout, reboot and shutdown.

![Aurora installer](distribution/installer.png)

### Development preview

**Persistent desktop** — On this Windows computer double-click **Aurora Desktop.cmd** in the project folder. The launcher uses the dedicated Ubuntu 24.04 WSL distribution **NovaOS-Dev** and its regular user **nova**. Wait for the chime, choose Guest and click **Enter desktop**. Double-click OS Lab on the desktop for the simulation dashboard. Preview.cmd also launches the native application. No Python runtime is required to play or demonstrate it.

The launcher builds changed sources in ~/nova-build and uses the existing executable on subsequent launches. The first build may take several minutes. Keep the project files together. On this host the workspace is available through Windows Explorer at `\\wsl.localhost\NovaOS-Dev\home\nova\NovaOS`. Copy your work out of WSL before removing a distribution.

**On another Ubuntu 24.04 computer** extract the source archive in a writable folder and run the following in a graphical session with a regular account that can install packages using sudo.

```bash
bash install-ubuntu.sh
bash launch.sh
```

The installation script installs build tools, Qt Quick and Multimedia runtime modules, fonts and codecs, then builds and tests. Use it on a fresh Ubuntu installation. The configured NovaOS-Dev account already has the dependencies. For another WSL distribution with WSLg, run these commands inside Ubuntu. The Windows shortcut assumes the local distribution and username above.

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
