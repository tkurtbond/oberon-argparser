MODULE Layout;

(* Options that test the layout of the usage: names that just fit before
   the descriptions' column and names one column wider, descriptions long
   enough to be wrapped, a word too long for a line, and no description;
   and --width, which sets the usage's width for a --help after it. *)

IMPORT ArgParser, Out;

VAR
  parser: ArgParser.Parser;

PROCEDURE DoHelp*(): BOOLEAN;
BEGIN
  parser.Usage;
  RETURN FALSE
END DoHelp;

PROCEDURE DoNothing*(): BOOLEAN;
BEGIN
  RETURN TRUE
END DoNothing;

PROCEDURE DoWidth*(val: LONGINT): BOOLEAN;
BEGIN
  ArgParser.SetWidth(SHORT(val));
  RETURN TRUE
END DoWidth;

PROCEDURE DoString*(VAR arg: ARRAY OF CHAR): BOOLEAN;
BEGIN
  Out.String('DoString called with "'); Out.String(arg); Out.String('"'); Out.Ln;
  RETURN TRUE
END DoString;

BEGIN
  parser := ArgParser.NewParser("layout [options]", NIL);

  parser.AddOption(ArgParser.MakeOption("h", "help", "Display help message and exit.", DoHelp));
  parser.AddOption(ArgParser.MakeStringOption("f", "fit-just-before", "The names are 29 columns wide, leaving one blank before the description.", DoString));
  parser.AddOption(ArgParser.MakeStringOption("o", "one-column-wider", "The names are 30 columns wide, so the description starts on the next line.", DoString));
  parser.AddOption(ArgParser.MakeOption("w", "wrap", "A description too long for one line is wrapped at the blanks between its words.  Two blanks after a sentence are kept within a line, and dropped where the line breaks.", DoNothing));
  parser.AddOption(ArgParser.MakeOption(0X, "long-word", "This line breaks before a word too long for any line: abcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyz, which is written whole.", DoNothing));
  parser.AddOption(ArgParser.MakeIntOption("W", "width", "End the usage's lines by this column, at least 50, in place of the width of the terminal; 0 for the terminal's.", DoWidth, 0, 9999));
  parser.AddOption(ArgParser.MakeOption("n", "", "", DoNothing));
  parser.AddOption(ArgParser.MakeOption(0X, "no-description-and-names-wider-than-the-column", "", DoNothing));

  parser.ParseArguments(1);
END Layout.
