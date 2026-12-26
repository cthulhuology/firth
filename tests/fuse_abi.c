#define FUSE_USE_VERSION 31
#include <fuse3/fuse.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <errno.h>
#include <unistd.h>
#include <sys/epoll.h>
_Static_assert(sizeof(void*) == 8 && sizeof(off_t) == 8, "Linux x86_64 required");
#define CHECK(x) do { if (!(x)) { fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x); failures++; } checks++; } while (0)
static int failures,checks;
int abi_layout(size_t operations,size_t stat,size_t fi,size_t args,size_t buf,size_t epoll) {
 return operations==sizeof(struct fuse_operations) && stat==sizeof(struct stat) && fi==sizeof(struct fuse_file_info) && args==sizeof(struct fuse_args) && buf==sizeof(struct fuse_buf) && epoll==sizeof(struct epoll_event) && offsetof(struct epoll_event,data)==4;
}
int abi_offsets(const size_t *p) {
 const size_t expected[]={offsetof(struct fuse_operations,getattr),offsetof(struct fuse_operations,truncate),offsetof(struct fuse_operations,open),offsetof(struct fuse_operations,read),offsetof(struct fuse_operations,write),offsetof(struct fuse_operations,release),offsetof(struct fuse_operations,readdir),offsetof(struct fuse_operations,poll)};
 return !memcmp(p,expected,sizeof expected);
}
int abi_args(const struct fuse_args *a) {
 return a->argc==2 && a->argv && !strcmp(a->argv[0],"forth-fuse3-test") && !strcmp(a->argv[1],"-d") && !a->argv[2] && !a->allocated;
}
struct listing { size_t used,limit; char names[8][32]; off_t offsets[8]; };
static int fill(void *arg,const char *name,const struct stat *st,off_t off,enum fuse_fill_dir_flags flags) {
 struct listing *l=arg; (void)st;(void)flags;
 if(l->used==l->limit) return 1;
 snprintf(l->names[l->used],32,"%s",name); l->offsets[l->used++]=off; return 0;
}
int abi_example(const struct fuse_operations *o) {
 struct stat s; struct fuse_file_info f={0}; char out[64]; struct listing l={.limit=8};
 failures=checks=0;
 CHECK(o->readlink && o->getattr && o->readdir && o->read && o->write && o->open && o->release && o->poll);
 memset(&s,0xa5,sizeof s); CHECK(o->getattr("/",&s,NULL)==0);
 CHECK(S_ISDIR(s.st_mode) && (s.st_mode&0777)==0700 && s.st_nlink==2);
 CHECK(s.st_uid==getuid() && s.st_gid==getgid());
 CHECK(o->getattr("/missing",&s,NULL)==-ENOENT);
 CHECK(o->readlink("/missing",out,sizeof out)==-ENOSYS);
 CHECK(o->getattr("/constants/name",&s,NULL)==0 && S_ISREG(s.st_mode) && s.st_size==11 && (s.st_mode&0777)==0444);
 CHECK(o->open("/constants/name",&f)==0); CHECK(f.direct_io && f.fh==1);
 memset(out,0xa5,sizeof out); CHECK(o->read("/constants/name",out,5,6,&f)==5);
 CHECK(!memcmp(out,"fuse3",5) && (unsigned char)out[5]==0xa5);
 CHECK(o->read("/constants/name",out,64,11,&f)==0);
 CHECK(o->read("/constants/name",out,64,500,&f)==0);
 CHECK(o->read("/constants/name",out,0,0,&f)==0);
 CHECK(o->read("/constants/name",out,1,-1,&f)==-EINVAL);
 CHECK(o->read("/missing",out,1,0,&f)==-ENOENT);
 CHECK(o->open("/",&f)==-EISDIR);
 CHECK(o->open("/missing",&f)==-ENOENT);
 f.flags=O_WRONLY; CHECK(o->open("/constants/name",&f)==-EROFS);
 f.flags=O_WRONLY|O_APPEND; CHECK(o->open("/parameters/enabled",&f)==-EINVAL);
 f.flags=O_RDWR; CHECK(o->open("/parameters/enabled",&f)==0);
 CHECK(o->write("/parameters/enabled","off\n",4,0,&f)==4);
 CHECK(o->read("/parameters/enabled",out,64,0,&f)==3 && !memcmp(out,"off",3));
 CHECK(o->write("/parameters/enabled","invalid",7,0,&f)==-EINVAL);
 CHECK(o->write("/parameters/enabled","on",2,1,&f)==-EINVAL);
 CHECK(o->write("/parameters/enabled","",0,0,&f)==-EINVAL);
 CHECK(o->read("/parameters/enabled",out,64,0,&f)==3 && !memcmp(out,"off",3));
 CHECK(o->write("/parameters/enabled","on",2,0,&f)==2);
 CHECK(o->read("/parameters/enabled",out,64,0,&f)==2 && !memcmp(out,"on",2));
 CHECK(o->truncate("/parameters/enabled",0,&f)==0);
 CHECK(o->truncate("/parameters/enabled",2,&f)==-EINVAL);
 CHECK(o->truncate("/constants/name",0,&f)==-EROFS);
 CHECK(o->write("/constants/name","a",1,0,&f)==-EROFS);
 f.flags=O_RDONLY; CHECK(o->open("/stats/opens",&f)==0);
 CHECK(o->read("/stats/opens",out,64,0,&f)==1 && out[0]=='3');
 CHECK(o->readdir("/",&l,fill,0,&f,0)==0 && l.used==5);
 CHECK(!strcmp(l.names[0],".") && !strcmp(l.names[1],"..") && !strcmp(l.names[4],"stats") && l.offsets[4]==5);
 l.used=0;l.limit=2; CHECK(o->readdir("/",&l,fill,0,&f,0)==0 && l.used==2);
 l.used=0;l.limit=8; CHECK(o->readdir("/",&l,fill,2,&f,0)==0 && l.used==3 && !strcmp(l.names[0],"constants"));
 l.used=0; CHECK(o->readdir("/",&l,fill,99,&f,0)==0 && l.used==0);
 CHECK(o->readdir("/",&l,fill,-1,&f,0)==-EINVAL);
 CHECK(o->readdir("/parameters",&l,fill,2,&f,0)==0 && l.used==1 && !strcmp(l.names[0],"enabled"));
 CHECK(o->readdir("/missing",&l,fill,0,&f,0)==-ENOENT);
 CHECK(o->readdir("/constants/name",&l,fill,0,&f,0)==-ENOTDIR);
 CHECK(o->release("/constants/name",&f)==0);
 unsigned events=0; CHECK(o->poll("/constants/name",&f,NULL,&events)==-ENOSYS);
 fprintf(stderr,"FUSE C-to-Forth callbacks: %d checks, %d failures\n",checks,failures);
 return failures;
}
int abi_guard(const struct fuse_operations *o) {
 char b;struct fuse_file_info f={0};return o->read("/constants/name",&b,1,0,&f)==-EIO;
}
