#include "frame_core.hpp"
#include <cassert>
#include <thread>
#include <cstdio>
int main(){
 using namespace frame;
 static_assert(gate(false,true)==Gate::WrongThread);
 static_assert(gate(true,false)==Gate::NoNativePath);
 static_assert(gate(true,true)==Gate::NoWorkerOwnership);
 static_assert(gate(true,true,true)==Gate::NoRenderFence);
 static_assert(gate(true,true,true,true)==Gate::NoLifetime);
 static_assert(gate(true,true,true,true,true)==Gate::Disabled);
 Buffer<8> b;Event e{},x{};e.call=42;e.kind=Boundary::ActionEnter;
 assert(!b.get(0,x));assert(b.put(e));assert(b.get(0,x)&&x.call==42&&x.kind==Boundary::ActionEnter);
 for(unsigned i=1;i<8;i++)assert(b.put(e));
 assert(!b.put(e)&&!b.get(8,x)&&b.next==9);
 Buffer<2048> concurrent;
 auto writer=[&](uint64_t id){Event z{};z.call=id;z.action=id;for(int i=0;i<512;i++)assert(concurrent.put(z));};
 std::thread a(writer,1),c(writer,2),d(writer,3),f(writer,4);
 // Readers may see unpublished slots but cannot read their partially written values.
 for(size_t i=0;i<2048;i++)if(concurrent.get(i,x))assert(x.call>=1&&x.call<=4&&x.call==x.action);
 a.join();c.join();d.join();f.join();
 unsigned seen[5]{};
 for(size_t i=0;i<2048;i++){assert(concurrent.get(i,x)&&x.call>=1&&x.call<=4&&x.call==x.action);++seen[x.call];}
 for(int i=1;i<=4;i++)assert(seen[i]==512);
 puts("PASS closed gate, bounded non-reused event buffer, concurrent publication");
}
