/* ArgParserHost.c - the part of ArgParserHost.Mod, poc's version, written
   in C: the width of the terminal on a file descriptor.  poc compiles it
   with the module, and links it wherever the module is, into a program or
   the library argparser.

   On Unix the request and the structure differ between Linux and the BSDs,
   which the system's headers know; on MS Windows the console's window is
   asked instead, for when poc runs there.  Either way the answer is 0 when
   fd is not a terminal, and is held to at most 9999, so that the module
   can take it as an INTEGER in either of poc's size models. */

#include <stdint.h>

static int32_t held(int32_t columns) {
  return columns < 0 ? 0 : columns > 9999 ? 9999 : columns;
}

#ifdef _WIN32
#include <windows.h>

int32_t argparser_host_columns(int32_t fd) {
  CONSOLE_SCREEN_BUFFER_INFO info;
  HANDLE h = GetStdHandle(fd == 2 ? STD_ERROR_HANDLE : STD_OUTPUT_HANDLE);
  if (h == NULL || h == INVALID_HANDLE_VALUE
      || !GetConsoleScreenBufferInfo(h, &info))
    return 0;
  return held(info.srWindow.Right - info.srWindow.Left + 1);
}

#else
#include <sys/ioctl.h>

int32_t argparser_host_columns(int32_t fd) {
  struct winsize w;
  if (ioctl(fd, TIOCGWINSZ, &w) != 0) return 0;
  return held(w.ws_col);
}
#endif
