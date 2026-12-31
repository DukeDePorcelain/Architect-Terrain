#include "lab_core.hpp"
#include <cstdio>
int main(int argc,char**argv){
 if(argc!=2)return 1;
 FILE*f=std::fopen(argv[1],"rb");if(!f)return 2;
 Node n{};n.size=65;n.samples=0x10000;lab::Words w{};
 if(fread(&n.base,4,1,f)!=1||fread(&n.step,4,1,f)!=1||fread(w.data(),4,w.size(),f)!=w.size())return 3;
 fclose(f);
 Layout l{};l.shift=6;l.unit=1;l.inv=1;l.sectorMetres=64;
 auto q=compare_node(n,l,31,29,w.data());if(q.n!=25||!q.pass(n.step))return 4;
 lab::Area a{};if(lab::area_for(2017.408,1877.818,a))return 5;
 lab::Plan p{};if(lab::make_plan(a,n,w,p))return 6;
 auto after=compare_node(n,l,31,29,p.after.data());
 if(!after.pass(n.step)||after.maxerr!=q.maxerr)return 7;
 unsigned changed=0;for(size_t i=0;i<w.size();++i)if(w[i]!=p.after[i]){++changed;if((w[i]&lab::MaterialMask)!=(p.after[i]&lab::MaterialMask))return 8;}
 if(changed!=36)return 9;
 double z0=lab::sample_height(n,w,2017.408-1984,1877.818-1856);
 double z1=lab::sample_height(n,p.after,2017.408-1984,1877.818-1856);
 if(std::abs(z1-z0-.5)>.0001)return 10;
 printf("PASS real terrain.dat sector 31,29; reference points=%u maxerr=%.5f; Z %.5f -> %.5f; 36 samples only\n",q.n,q.maxerr,z0,z1);
}
