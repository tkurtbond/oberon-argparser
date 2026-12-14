MODULE ArgParserHost;

(* What ArgParser needs of the host system: the width of the terminal its
   usage goes to.  This is voc's version, with the interface of poc's,
   ../ArgParserHost.Mod, and of VAX/VMS's, ../vms/ArgParserHost.Mod.  It is
   in voc/, as Err.Mod is, so that a tool that looks for an imported
   module's source beside the module importing it (pocls does) finds poc's.

   Its C is written inline, as voc's Platform does: the lines of the code
   procedures named A..., which start with #, go into the generated C as
   they are, in this order, and define argparser_host_columns(fd, w), the
   width of the terminal on file descriptor fd, or 0 if fd is not a
   terminal, with w the address of a buffer for its struct winsize.  voc
   copies only lines starting with # this way, so it is a macro, not a
   function.  On MS Windows it is 0, and the usage is 79 columns wide
   unless COLUMNS says otherwise. *)

IMPORT SYSTEM;

PROCEDURE -Aa '#ifdef _WIN32';
PROCEDURE -Ab '#define argparser_host_columns(fd, w) 0';
PROCEDURE -Ac '#else';
PROCEDURE -Ad '#include <sys/ioctl.h>';
PROCEDURE -Ae '#define argparser_host_columns(fd, w) (ioctl((fd), TIOCGWINSZ, (struct winsize *)(w)) == 0 ? ((struct winsize *)(w))->ws_col : 0)';
PROCEDURE -Af '#endif';

PROCEDURE -CColumns(fd: LONGINT; w: SYSTEM.ADDRESS): LONGINT
  "argparser_host_columns(fd, w)";

(* The number of columns of the terminal standard output goes to (standard
   error if err), at most 9999; 0 if it is not a terminal or its width is
   unknown. *)
PROCEDURE Columns*(err: BOOLEAN): INTEGER;
VAR
  w: ARRAY 16 OF LONGINT;  (* Room for a struct winsize, which is 8 bytes. *)
  fd, columns: LONGINT;
BEGIN
  IF err THEN fd := 2 ELSE fd := 1 END;
  columns := CColumns(fd, SYSTEM.ADR(w));
  IF columns < 0 THEN columns := 0 ELSIF columns > 9999 THEN columns := 9999 END;
  RETURN SHORT(columns)
END Columns;

END ArgParserHost.
