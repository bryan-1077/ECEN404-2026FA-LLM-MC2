"""Small Linux process owner for EQY and its independently grouped solvers."""
import os
import signal
import subprocess
import time
from pathlib import Path


def session_groups(session):
    if session == os.getsid(0):
        raise RuntimeError('Refusing to signal the caller session')
    groups = set()
    for path in Path('/proc').glob('[0-9]*/stat'):
        try:
            fields = path.read_text().rsplit(')', 1)[1].split()
            if int(fields[3]) == session and fields[0] not in ('Z', 'X'):
                groups.add(int(fields[2]))
        except (OSError, ValueError, IndexError):
            pass
    return groups


def stop_session(session):
    # EQY and SBY create new process groups within the inherited session.
    # Killing just the Popen process group would leave solver children alive.
    for number in (signal.SIGTERM, signal.SIGKILL):
        for group in session_groups(session):
            try:
                os.killpg(group, number)
            except ProcessLookupError:
                pass
        if number == signal.SIGTERM:
            deadline = time.monotonic() + 2
            while session_groups(session) and time.monotonic() < deadline:
                time.sleep(.05)


def run_command(command, directory, name, seconds, environment, heartbeat=30,
                capture_output=False):
    """No shell; logs remain available on success, error, timeout or interruption."""
    directory = Path(directory)
    log = directory / (name + '.log')
    started, timed_out, process = time.monotonic(), False, None
    captured = None
    # Overrides augment the sourced tool environment rather than replacing it.
    child_environment = dict(os.environ)
    child_environment.update(environment or {})
    with log.open('w') as stream:
        try:
            process = subprocess.Popen(command, cwd=str(directory), env=child_environment,
                                       stdin=subprocess.DEVNULL,
                                       stdout=subprocess.PIPE if capture_output else stream,
                                       stderr=subprocess.PIPE if capture_output else subprocess.STDOUT,
                                       start_new_session=True)
            if capture_output:
                # Short metadata probes need EOF/exit, not heartbeat polling.
                # communicate drains both pipes, including stderr-only output.
                try:
                    captured = process.communicate(timeout=max(0, seconds - (time.monotonic() - started)))
                except subprocess.TimeoutExpired:
                    timed_out = True
            else:
                while process.poll() is None:
                    remaining = seconds - (time.monotonic() - started)
                    if remaining <= 0:
                        timed_out = True
                        break
                    try:
                        process.wait(timeout=min(heartbeat, remaining))
                    except subprocess.TimeoutExpired:
                        if time.monotonic() - started < seconds:
                            print('Agent 4: {} running ({:.0f}s); log: {}'.format(
                                name, time.monotonic() - started, log), flush=True)
        finally:
            if process is not None:
                # Version commands launch no solvers. Once communicate has
                # observed their exit and EOF, avoid a node-wide /proc scan.
                # Timeouts/interruption and normal proof runs still clean the
                # entire owned session, including separate solver groups.
                if not capture_output or captured is None:
                    stop_session(process.pid)
                if capture_output:
                    if captured is None:
                        # Retains output already read before a timeout, then
                        # drains any final diagnostics from the terminated child.
                        captured = process.communicate(timeout=5)
                    stdout, stderr = (value.decode('utf-8', errors='replace') for value in captured)
                    (directory / (name + '_stdout.log')).write_text(stdout)
                    (directory / (name + '_stderr.log')).write_text(stderr)
                    stream.write(stdout)
                    stream.write(stderr)
                else:
                    process.wait(timeout=5)
    result = dict(command=command, session_id=process.pid,
                  return_code=process.returncode, timed_out=timed_out,
                  runtime_seconds=round(time.monotonic() - started, 3), log=str(log))
    if capture_output:
        result.update(stdout=stdout, stderr=stderr,
                      stdout_log=str(directory / (name + '_stdout.log')),
                      stderr_log=str(directory / (name + '_stderr.log')))
    return result
