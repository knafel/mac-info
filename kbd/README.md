# Keyboard extensions

## Tools installed through the corresponding websites
- Antivirus (Bitdefender)
- DisplayLink Manager

## Tools / apps installed via `brew`

- Homebrew app (brew UI)
- Scroll-reverser
- Nerd font: fira code (required for the prompt)
- Prompt: Starship 
- Joplin
- Fuse-t (required for NAS access via SMB)
- Vercrypt (vercrypt-fuse-t)
- Zed
- Rustup and Rust

## Directory jumper

The [`zjyo`](https://github.com/syndbg/zjyo) tool is installed by build from Rust source rather than through `brew`. the `brew` download had some vulnerabilities in one required library.

## Keyboard definitions

The definitions as described further below enable use of polish characters by preceding the corresponding keys with `<Ctrl-Alt>` or `<Ctrl-Alt-Shift>`.
```
  <Ctrl-Alt-Shift>A  ==> Ą
  <Ctrl-Alt>a        ==> ą
  <Ctrl-Alt-Shift>C  ==> Ć
  <Ctrl-Alt>c        ==> ć
  <Ctrl-Alt-Shift>E  ==> Ę
  <Ctrl-Alt>e        ==> ę
  <Ctrl-Alt-Shift>L  ==> Ł
  <Ctrl-Alt>l        ==> ł
  <Ctrl-Alt-Shift>N  ==> Ń
  <Ctrl-Alt>ñ        ==> ń 
  <Ctrl-Alt-Shift>O  ==> Ó
  <Ctrl-Alt>o        ==> ó
  <Ctrl-Alt-Shift>S  ==> Ś
  <Ctrl-Alt>s        ==> ś
  <Ctrl-Alt-Shift>X  ==> Ź
  <Ctrl-Alt>x        ==> ź
  <Ctrl-Alt-Shift>Z  ==> Ż
  <Ctrl-Alt>z        ==> ż
```

Additional keys:
```
  <Ctrl-Alt>^        ==> ~
  <Alt>2             ==> @
```
  
### Keyboard Layouts

The `Swiss-German Polish.keylayout` is created using the [Ukelele](https://software.sil.org/ukelele/) software, version 3.7.2 for Mac. Optional file `Swiss-German Polish.icns` is created with Internet free tools. 
Both these files should be copied either to `~/Library/Keyboard\ Layouts` (for single user) or to `/Library/Keyboard\ Layouts` (for all users.)

Links:
- [Syntax of `.keylayout` file on Mac](https://gist.github.com/lancejpollard/b2377a181b5049654abe140cd843b84c)

### KeyBindings

The keys not predsent on the laptop keyboard, but supported by the external keyboard are defined in `DefaultKeyBinding.dict`.  This file should be copied into `~/Library/KeyBindings`.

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
}
```
Links:
- [KeyBindings](https://github.com/ttscoff/KeyBindings/blob/master/DefaultKeyBinding.dict)
- [Text System Defaults and Key Bindings](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/EventOverview/TextDefaultsBindings/TextDefaultsBindings.html)
- [How-to: macOS Key bindings](https://ss64.com/mac/syntax-keybindings.html)
- [MacOS - Keyboard Mappings](https://solariz.de/posts/25/macos_keyboard_mappings/)
- [Mac OS X Keybinding Key Syntax](http://xahlee.info/kbd/osx_keybinding_key_syntax.html)
- [Mac: Create Custom Keyboard Layout](http://xahlee.info/kbd/osx_keybinding.html)

The `DefaultKeyBinding.dict` below is obsolete as it did not implement the functionality as intended.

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
