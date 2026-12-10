#include "../file_picker.h"
#include "saf.h"
int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,const char*filter,const char*name){
 if(mode==SELENE_PICKER_OPEN_FOLDER)return SeleneSafOpenFolder();
 if(mode==SELENE_PICKER_OPEN_FILE)return SeleneSafOpenFilePicker(filter);
 if(mode==SELENE_PICKER_SAVE_FILE)return SeleneSafOpenSavePicker(filter,name);
 return 0;
}
int SelenePlatformFilePickerPoll(char*out,size_t size){
 if(SeleneSafIsOpenFolderPending())return 0;
 if(SeleneSafPollOpenFolder(out,size))return 1;
 if(SeleneSafPollFile(out,size))return 1;
 return SeleneSafWasOpenFolderCancelled()?-1:0;
}
void SelenePlatformFilePickerCancel(void){}
int SelenePlatformFilePickerIsPending(void){return SeleneSafIsOpenFolderPending();}
