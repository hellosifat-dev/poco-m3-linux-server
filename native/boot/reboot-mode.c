#include <unistd.h>
#include <sys/syscall.h>
int main(int c, char **v) { sync(); return syscall(SYS_reboot, 0xfee1dead, 672274793, 0xA1B2C3D4, c > 1 ? v[1] : ""); }
