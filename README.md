# mac-info

## KeyBindings

- [KeyBindings](https://github.com/ttscoff/KeyBindings/blob/master/DefaultKeyBinding.dict)
- [Text System Defaults and Key Bindings](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/EventOverview/TextDefaultsBindings/TextDefaultsBindings.html)
- [How-to: macOS Key bindings](https://ss64.com/mac/syntax-keybindings.html)
- [MacOS - Keyboard Mappings](https://solariz.de/posts/25/macos_keyboard_mappings/)

```plist
{
  /* Remap Home / End keys to be correct */
  "\UF729" = (moveToBeginningOfLine:); /* Home */
  "\UF72B" = (moveToEndOfLine:); /* End */
  "$\UF729" = (moveToBeginningOfLineAndModifySelection:); /* Shift + Home */
  "$\UF72B" = (moveToEndOfLineAndModifySelection:); /* Shift + End */
  "^\UF729" = (moveToBeginningOfDocument:); /* Ctrl + Home */
  "^\UF72B" = (moveToEndOfDocument:); /* Ctrl + End */
  "$^\UF729" = (moveToBeginningOfDocumentAndModifySelection:); /* Shift + Ctrl + Home */
  "$^\UF72B" = (moveToEndOfDocumentAndModifySelection:); /* Shift + Ctrl + End */

  /* Remap ¿´§‘æ¶ to ´~[]{} */
/* unfortunately does not work ...
  "~¿" = (insertText:, "´");
  "~´" = (insertText:, "~");
  "~§" = (insertText:, "[");
  "~‘" = (insertText:, "]");
  "~æ" = (insertText:, "{");
  "~¶" = (insertText:, "}");
*/

  /* Polish characters: <alt-gr> + <char> or <alt-gr> + <shift> + <char> */
  "~A" = (insertText:, "Ą");
  "~a" = (insertText:, "ą");
  "~C" = (insertText:, "Ć");
  "~c" = (insertText:, "ć");
  "~E" = (insertText:, "Ę");
  "~e" = (insertText:, "ę");
  "~L" = (insertText:, "Ł");
  "~l" = (insertText:, "ł");
  "~N" = (insertText:, "Ń");
  "~ñ" = (insertText:, "ń"); /* <alt-gr> + 'n' + ' ' */
  "~O" = (insertText:, "Ó");
  "~o" = (insertText:, "ó");
  "~S" = (insertText:, "Ś");
  "~s" = (insertText:, "ś");
  "~X" = (insertText:, "Ź");
  "~x" = (insertText:, "ź");
  "~Z" = (insertText:, "Ż");
  "~z" = (insertText:, "ż");
}
```
