#define _POSIX_C_SOURCE 200809L
#include "../file_picker.h"
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
static pid_t s_child=-1; static int s_pipe=-1; static char s_buffer[8192]; static size_t s_used; static int s_done,s_cancelled;
int SelenePlatformFilePickerOpen(SeleneFilePickerMode mode,const char*filter,const char*name){
 (void)filter;(void)name;if(s_child>0||s_pipe>=0)return 0;int fds[2];if(pipe(fds))return 0;pid_t pid=fork();if(pid<0){close(fds[0]);close(fds[1]);return 0;}
 if(!pid){dup2(fds[1],STDOUT_FILENO);close(fds[0]);close(fds[1]);if(mode==SELENE_PICKER_OPEN_FOLDER)execlp("zenity","zenity","--file-selection","--directory",(char*)NULL);else if(mode==SELENE_PICKER_SAVE_FILE)execlp("zenity","zenity","--file-selection","--save",(char*)NULL);else execlp("zenity","zenity","--file-selection",(char*)NULL);_exit(127);}
 close(fds[1]);fcntl(fds[0],F_SETFL,fcntl(fds[0],F_GETFL)|O_NONBLOCK);s_child=pid;s_pipe=fds[0];s_used=0;s_done=0;s_cancelled=0;return 1;}
int SelenePlatformFilePickerPoll(char*out,size_t size){
 if(s_child<=0&&!s_done)return -1;if(!s_done){char chunk[512];for(;;){ssize_t n=read(s_pipe,chunk,sizeof(chunk));if(n>0){size_t take=(size_t)n;if(take>sizeof(s_buffer)-1-s_used)take=sizeof(s_buffer)-1-s_used;memcpy(s_buffer+s_used,chunk,take);s_used+=take;}else if(n<0&&errno==EINTR)continue;else break;}
 int status=0;pid_t r=waitpid(s_child,&status,WNOHANG);if(r==0)return 0;if(r<0&&errno!=ECHILD)return 0;s_done=1;close(s_pipe);s_pipe=-1;s_child=-1;while(s_used&&(s_buffer[s_used-1]=='\n'||s_buffer[s_used-1]=='\r'))--s_used;s_buffer[s_used]=0;s_cancelled=!WIFEXITED(status)||WEXITSTATUS(status)!=0||!s_used;}
 if(s_cancelled){s_done=0;s_cancelled=0;s_used=0;return -1;}if(!out||!size||s_used+1>size)return -1;memcpy(out,s_buffer,s_used+1);s_done=0;s_used=0;return 1;}
void SelenePlatformFilePickerCancel(void){if(s_child>0){kill(s_child,SIGTERM);waitpid(s_child,NULL,0);}if(s_pipe>=0)close(s_pipe);s_child=-1;s_pipe=-1;s_used=0;s_done=0;s_cancelled=1;}
int SelenePlatformFilePickerIsPending(void){return s_child>0;}
