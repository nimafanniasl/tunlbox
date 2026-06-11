import subprocess
from subprocess import Popen, PIPE
from pathlib import Path

_sudo_password = ""

def run_with_sudo(command):
    global _sudo_password
    command = command.split()

    p = Popen(['sudo', '-S'] + command, stdin=PIPE, stderr=PIPE, stdout=PIPE,
        universal_newlines=True)
    p.stdin.write(_sudo_password + "\n")
    p.stdin.flush()

    return p

def set_root_passwd(entered_passwd):
    global _sudo_password
    _sudo_password = entered_passwd

def test_sudo(sudo_pwd):
        if not Path('/usr/bin/sudo').exists():
            return False

        try:
            # If cached credentials exist, don't prompt.
            if subprocess.run(['/usr/bin/sudo', '-n', 'true'],
                            stdout=subprocess.PIPE,
                            stderr=subprocess.PIPE).returncode == 0:
                return True
            if sudo_pwd is None:
                return False
            # Validate provided password.
            p = subprocess.run(
                ['/usr/bin/sudo', '-S', '-p', '', 'true'],
                input=(sudo_pwd + '\n').encode(),
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                check=False
            )
            return p.returncode == 0
        except Exception:
            return False