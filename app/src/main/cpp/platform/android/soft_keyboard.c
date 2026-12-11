#include "saf.h"

#include <stddef.h>
#include <string.h>

void ShowSoftKeyboard(void) { (void)SeleneAndroidShowSoftKeyboard(); }
void HideSoftKeyboard(void) { (void)SeleneAndroidHideSoftKeyboard(); }
int GetLastSoftKeyCode(void) { return SeleneAndroidGetLastSoftKeyCode(); }
unsigned short GetLastSoftKeyLabel(void)
{
    return (unsigned short)SeleneAndroidGetLastSoftKeyLabel();
}
int GetLastSoftKeyUnicode(void) { return SeleneAndroidGetLastSoftKeyUnicode(); }

char GetLastSoftKeyChar(void)
{
    int key = GetLastSoftKeyCode();
    if (key == 66) return '\n';
    if (key == 67) return '\b';
    if (key == 0) return '\0';
    int unicode = GetLastSoftKeyUnicode();
    return unicode > 0xFF ? '?' : (char)unicode;
}

void ClearLastSoftKey(void) { (void)SeleneAndroidClearLastSoftKey(); }

void SoftKeyboardEditText(char *text, unsigned int size)
{
    if (text == NULL || size == 0) return;
    char value = GetLastSoftKeyChar();
    if (value == '\0') return;

    size_t length = 0;
    while (length < size && text[length] != '\\0') length++;
    if (length >= size) {
        text[size - 1] = '\0';
        length = size - 1;
    }

    if (value == '\b') {
        if (length > 0) text[length - 1] = '\0';
    } else if (length + 1 < size) {
        text[length] = value;
        text[length + 1] = '\0';
    }
    ClearLastSoftKey();
}
