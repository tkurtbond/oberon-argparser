MODULE ArgParserHost;

(* What ArgParser needs of the host system: the width of the terminal its
   usage goes to.  This is the version for poc on Unix (and, through its
   part in C, ArgParserHost.c, on MS Windows); voc/ArgParserHost.Mod is
   voc's, and vms/ArgParserHost.Mod is VAX/VMS's, each with this
   interface.  It is beside ArgParser.Mod so that a tool that looks for an
   imported module's source beside the module importing it (pocls does)
   finds poc's. *)

IMPORT SYSTEM;

(* ArgParserHost.c: the columns of the terminal on file descriptor fd, at
   most 9999 so that it fits an INTEGER in either size model; 0 if fd is
   not a terminal.  It is in C because TIOCGWINSZ and struct winsize differ between
   Linux and the BSDs, which poc's declarations cannot follow. *)
PROCEDURE ["C", "argparser_host_columns"] CColumns(fd: SYSTEM.INT32): SYSTEM.INT32;

(* The number of columns of the terminal standard output goes to (standard
   error if err), or 0 if it is not a terminal or its width is unknown. *)
PROCEDURE Columns*(err: BOOLEAN): INTEGER;
VAR fd: SYSTEM.INT32;
BEGIN
  IF err THEN fd := 2 ELSE fd := 1 END;
  RETURN SYSTEM.VAL(INTEGER, CColumns(fd))
END Columns;

END ArgParserHost.
