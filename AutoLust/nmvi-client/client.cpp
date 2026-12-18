#include <nmvi.h>
static const char* names[]={"Comet","Carbonizzare","Cypher","Banshee","Baller ST","Kamacho","Growler"};
static void focus(const NMVI_Host* host,unsigned row){
 if(host && host->log && row>=1 && row<=7) host->log("autolust",names[row-1]);
}
static void select(const NMVI_Host* host,unsigned row){
 if(host && host->toast && row>=1 && row<=7) host->toast(names[row-1]);
}
static void back(const NMVI_Host* host){
 if(host && host->log) host->log("autolust","Catalogue closed");
}
static const NMVI_Client client={sizeof(NMVI_Client),NMVI_ABI_VERSION,"autolust",focus,select,back};
NMVI_CLIENT_EXPORT const NMVI_Client* NMVI_GetClient(){return &client;}
