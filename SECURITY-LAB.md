# Aurora Security Lab

Open **Security Lab** from the Aurora desktop or **Security** from its dock.

- **Process Detective** reads the currently visible Linux process records from /proc. Filter by PID or name, then select a row to inspect its parent, state and start time. Refresh compares PID and start time to the previous sample. Processes can start and exit between samples. The snapshot does not establish who launched a process.
- **Incident Replay** has two synthetic cases. Predict whether a login session can be linked to a process, reveal the records one at a time and compare your answer with the evidence. One case has a matching session identifier. The other supplies only timestamps.
- **AI Evidence Tutor** unlocks after the last record is revealed. The built-in questions work offline. Select an evidence button to jump to the relevant record in the replay. For free-text questions, run a local Ollama server at 127.0.0.1:11434, enter the name of an installed local model and choose **Ask local AI**. Only the typed question and a request to select a topic go to Ollama. Aurora supplies the answer and record links from the selected case. [Ollama API reference](https://docs.ollama.com/api/generate)

## Install the desktop update on Aurora OS 1.0

The update is for the x86-64 Polaris guest. Use the [Polaris 1.0 release](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.0.0) if you need to install a fresh VM first.

Download **Aurora-Security-Lab-amd64.tar.gz** and its SHA-256 file from the [Security Lab release](https://github.com/Moosa0320/Aurora-OS/releases/tag/v1.1.0-security-lab). Copy both files to your Aurora guest. In the Linux terminal, go to that folder, verify the archive and extract it.

```sh
sha256sum -c Aurora-Security-Lab-amd64.tar.gz.sha256 &&
    tar -xzf Aurora-Security-Lab-amd64.tar.gz
```

Close Aurora to return to the LXQt desktop. From LXQt's terminal, run the update as a regular user to try it first.

```sh
AURORA_SESSION=1 ./Aurora-Security-Lab/aurora
```

To apply it to the desktop that launches at sign-in, close the test window and run these commands. The backup is kept for rollback.

```sh
sudo cp -n /usr/local/bin/aurora /usr/local/bin/aurora.polaris-1.0
sudo install -m 755 ./Aurora-Security-Lab/aurora /usr/local/bin/aurora
```

Start Aurora from the application menu or sign out and back in. Close Aurora and run this command to roll back.

```sh
sudo install -m 755 /usr/local/bin/aurora.polaris-1.0 /usr/local/bin/aurora
```

For source builds on Ubuntu, follow the repository README. ISO builders can include Security Lab by compiling the updated source and following the distribution build guide.
