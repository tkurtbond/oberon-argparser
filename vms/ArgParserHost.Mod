MODULE ArgParserHost;

(* What ArgParser needs of the host system: the width of the terminal its
   usage goes to.  This is the version for poc on VAX/VMS, with the
   interface of poc's, ../ArgParserHost.Mod, and of voc's,
   ../voc/ArgParserHost.Mod.  It is in vms/, as opp's vms/OppHost.Mod is,
   and a VAX build (opp's vaxGNUmakefile) takes it in place of poc's.

   The width is the terminal's page width, the one SET TERMINAL/WIDTH
   sets: $GETDVIW's DVI$_DEVBUFSIZ for SYS$OUTPUT (SYS$ERROR), when its
   device class, DVI$_DEVCLASS, is DC$_TERM.  A disk file, as in a batch
   job or with /OUTPUT, has no width. *)

IMPORT SYSTEM;

CONST
  deviceClass = 4;       (* DVI$_DEVCLASS *)
  deviceBufferSize = 8;  (* DVI$_DEVBUFSIZ: a terminal's page width *)
  terminalClass = 66;    (* DC$_TERM *)

TYPE
  Iosb = RECORD
    status, count, terminator, terminatorSize: SYSTEM.CARD16
  END;

  ItemList = RECORD
    length, code: SYSTEM.CARD16;
    address, returnLength: SYSTEM.ADDRESS;
    end: SYSTEM.CARD32
  END;

PROCEDURE ["VMS", "SYS$GETDVIW"] GetDeviceInformation(efn, chan: SYSTEM.CARD32;
  name-: ARRAY OF CHAR; VAR items: ItemList; VAR status: Iosb;
  routine, parameter, unused: SYSTEM.ADDRESS): SYSTEM.INT32;

(* The item code of SYS$OUTPUT (SYS$ERROR if err), or 0 if $GETDVIW fails.
   The names are literals, so that the descriptor poc passes for each
   holds just the name. *)
PROCEDURE Item(err: BOOLEAN; code: INTEGER): SYSTEM.INT32;
VAR value: SYSTEM.CARD32; items: ItemList; status: Iosb; result: SYSTEM.INT32;
BEGIN
  value := 0;
  items.length := 4; items.code := SYSTEM.VAL(SYSTEM.CARD16, code);
  items.address := SYSTEM.ADR(value); items.returnLength := 0; items.end := 0;
  IF err THEN
    result := GetDeviceInformation(0, 0, "SYS$ERROR", items, status, 0, 0, 0)
  ELSE
    result := GetDeviceInformation(0, 0, "SYS$OUTPUT", items, status, 0, 0, 0)
  END;
  IF ODD(result) & ODD(status.status) THEN
    RETURN SYSTEM.VAL(SYSTEM.INT32, value)
  ELSE
    RETURN 0
  END
END Item;

(* The number of columns of the terminal standard output goes to (standard
   error if err), at most 9999; 0 if it is not a terminal or its width is
   unknown. *)
PROCEDURE Columns*(err: BOOLEAN): INTEGER;
VAR columns: SYSTEM.INT32;
BEGIN
  columns := 0;
  IF Item(err, deviceClass) = terminalClass THEN
    columns := Item(err, deviceBufferSize);
    IF columns < 0 THEN columns := 0 ELSIF columns > 9999 THEN columns := 9999 END
  END;
  RETURN SYSTEM.VAL(INTEGER, columns)
END Columns;

END ArgParserHost.
