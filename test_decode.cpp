#include "decode.hpp"
int main(){
 float h=0; Sample s{};
 if(!valid_grid(64,65,0)||!valid_grid(64,33,1)||!valid_grid(64,17,2)||valid_grid(64,65,1)||valid_grid(64,1,7)||valid_grid(64,65,255))return 1;
 if(!decode_height((100u<<20)|0xff000,10,.5f,h)||h!=60)return 2;
 if(decode_sample((100u<<20)|0xff000,10,.5f,s))return 3;
 if(!decode_sample((100u<<20)|0x23021,10,.5f,s)||s.height!=60||s.weight[0]!=10)return 4;
 if(decode_height(0,0,-1,h))return 5;
 return 0;
}
