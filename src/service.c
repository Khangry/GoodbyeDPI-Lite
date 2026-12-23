/* GoodbyeDPI Lite native SCM dispatcher. */
#include <windows.h>
#include "service.h"

static SERVICE_STATUS status;
static SERVICE_STATUS_HANDLE handle;
static SRWLOCK lock = SRWLOCK_INIT;
static int saved_argc;
static char **saved_argv;

static void report(DWORD state, DWORD result)
{
    status.dwServiceType = SERVICE_WIN32_OWN_PROCESS;
    status.dwCurrentState = state;
    status.dwControlsAccepted = state == SERVICE_RUNNING ?
        SERVICE_ACCEPT_STOP | SERVICE_ACCEPT_SHUTDOWN : 0;
    status.dwWin32ExitCode = result ? ERROR_SERVICE_SPECIFIC_ERROR : NO_ERROR;
    status.dwServiceSpecificExitCode = result;
    status.dwWaitHint = (state == SERVICE_START_PENDING || state == SERVICE_STOP_PENDING)
        ? 30000 : 0;
    status.dwCheckPoint = status.dwWaitHint ? 1 : 0;
    SetServiceStatus(handle, &status);
}

static void WINAPI control(DWORD code)
{
    AcquireSRWLockExclusive(&lock);
    if (status.dwCurrentState == SERVICE_RUNNING &&
        (code == SERVICE_CONTROL_STOP || code == SERVICE_CONTROL_SHUTDOWN)) {
        report(SERVICE_STOP_PENDING, 0);
        request_stop();
    }
    ReleaseSRWLockExclusive(&lock);
}

void service_ready(void)
{
    if (!handle) return;
    AcquireSRWLockExclusive(&lock);
    report(SERVICE_RUNNING, 0);
    ReleaseSRWLockExclusive(&lock);
}

static void WINAPI service_main(DWORD count, LPSTR *args)
{
    (void)count;
    (void)args;
    handle = RegisterServiceCtrlHandlerA("GoodbyeDPILite", control);
    if (!handle) return;
    AcquireSRWLockExclusive(&lock);
    report(SERVICE_START_PENDING, 0);
    ReleaseSRWLockExclusive(&lock);
    DWORD result = (DWORD)run_filters(saved_argc, saved_argv);
    AcquireSRWLockExclusive(&lock);
    report(SERVICE_STOPPED, result);
    ReleaseSRWLockExclusive(&lock);
}

int service_register(int argc, char **argv)
{
    SERVICE_TABLE_ENTRYA table[] = {{"GoodbyeDPILite", service_main}, {NULL, NULL}};
    /* The dispatcher blocks for the entire lifetime of service_main. */
    saved_argc = argc;
    saved_argv = argv;
    if (StartServiceCtrlDispatcherA(table)) return 0;
    if (GetLastError() != ERROR_FAILED_SERVICE_CONTROLLER_CONNECT) return 1;
    return run_filters(argc, argv);
}
