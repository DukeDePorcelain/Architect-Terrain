#include "decode.hpp"
int main(){Sample s{};if(!decode_sample((100u<<20)|(3u<<12)|(2u<<16)|0x321u,10,0.5f,s))return 1;if(s.height!=60||s.slot[0]!=1||s.slot[1]!=2||s.slot[2]!=3||s.weight[0]!=10)return 2;if(decode_sample(0xff000,0,1,s))return 3;if(decode_sample(0,0,-1,s))return 4;return 0;}
