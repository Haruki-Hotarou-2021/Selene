#include "../file_picker.h"
#include <stdlib.h>
#include <string.h>
#ifdef __EMSCRIPTEN__
#include <emscripten.h>
static char*s_result;static int s_pending,s_cancelled;
EMSCRIPTEN_KEEPALIVE void SeleneWebFilePickerComplete(const char*v){free(s_result);s_result=NULL;if(v&&*v){size_t n=strlen(v)+1;s_result=(char*)malloc(n);if(s_result)memcpy(s_result,v,n);s_cancelled=0;}else s_cancelled=1;s_pending=0;}
EM_JS(void,selene_web_picker_open,(int mode),{const old=document.getElementById('selene-file-picker');if(old)old.remove();if(mode===1){_SeleneWebFilePickerComplete(0);return;}const input=document.createElement('input');input.id='selene-file-picker';input.type='file';if(mode===2){input.webkitdirectory=true;input.directory=true;}input.style.display='none';document.body.appendChild(input);input.addEventListener('change',()=>{let value='';if(input.files&&input.files.length){const f=input.files[0];value=f.webkitRelativePath||f.name;}const n=lengthBytesUTF8(value)+1;const p=_malloc(n);stringToUTF8(value,p,n);_SeleneWebFilePickerComplete(p);_free(p);input.remove();},{once:true});input.addEventListener('cancel',()=>{_SeleneWebFilePickerComplete(0);input.remove();},{once:true});input.click();});
int SelenePlatformFilePickerOpen(SeleneFilePickerMode m,const char*f,const char*n){(void)f;(void)n;if(s_pending||m==SELENE_PICKER_SAVE_FILE)return 0;free(s_result);s_result=NULL;s_cancelled=0;s_pending=1;selene_web_picker_open((int)m);return 1;}
int SelenePlatformFilePickerPoll(char*out,size_t z){if(s_pending)return 0;if(s_cancelled||!s_result){s_cancelled=0;return -1;}size_t n=strlen(s_result)+1;if(!out||n>z)return -1;memcpy(out,s_result,n);free(s_result);s_result=NULL;return 1;}
void SelenePlatformFilePickerCancel(void){free(s_result);s_result=NULL;s_pending=0;s_cancelled=1;}int SelenePlatformFilePickerIsPending(void){return s_pending;}
#else
int SelenePlatformFilePickerOpen(SeleneFilePickerMode m,const char*f,const char*n){(void)m;(void)f;(void)n;return 0;}int SelenePlatformFilePickerPoll(char*out,size_t n){(void)out;(void)n;return -1;}void SelenePlatformFilePickerCancel(void){}int SelenePlatformFilePickerIsPending(void){return 0;}
#endif
