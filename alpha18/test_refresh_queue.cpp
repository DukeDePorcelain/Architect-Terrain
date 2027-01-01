#include "refresh_queue.hpp"
#include <cstdio>
#include <cstdlib>
#define CHECK(x) do{if(!(x)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#x);std::exit(1);}}while(0)
using namespace refresh_queue;
int main(){
 Queue q;Book b;
 const int cell=123;Identity n{0x10000,0x20000,cell,80,2},n2{0x30000,0x40000,cell,96,1};
 auto r=q.begin();q.publish(cell,r,1000,90,92);
 CHECK(q.pending()==1&&q.due(1000).size()==1);
 CHECK(b.begin(n,r,1000));CHECK(b.decision(n,r,1001)==Decision::Delay);
 // Callback arrives while native unload is running. Native return cannot overwrite success.
 b.parse_start(n,r,1005);CHECK(b.parse_success(n,r,1011)==11);
 b.native_result(n,r,1012,true);CHECK(b.decision(n,r,1012)==Decision::Done);
 CHECK(b.decision(n2,r,1012)==Decision::Ready);
 // Two nodes in one XY cell: one callback is not whole-cell completion.
 CHECK(!q.observe(cell,r,1012,Scan::Streaming));CHECK(q.pending()==1&&q.due(1100).empty());
 CHECK(q.due(1132).size()==1);
 // New raise or undo supersedes in-flight revision and merges unresolved vertical extent.
 auto newer=q.begin();q.publish(cell,newer,1140,88,91);
 CHECK(q.cells.at(cell).low==88&&q.cells.at(cell).high==92);
 CHECK(!q.observe(cell,r,1141,Scan::Complete));CHECK(q.pending()==1);
 b.prune(q);CHECK(!b.find(n,r));CHECK(b.decision(n,newer,1141)==Decision::Ready);
 CHECK(b.begin(n,newer,1141));
 // Native busy return doesn't burn a retry.
 b.native_result(n,newer,1142,false);CHECK(b.find(n,newer)->attempts==0);
 CHECK(b.decision(n,newer,1157)==Decision::Delay&&b.decision(n,newer,1158)==Decision::Ready);
 // Invalid decoded buffer: parse_start invalidates the previous success and lets a retry happen.
 CHECK(b.begin(n,newer,1158));b.native_result(n,newer,1159,true);b.parse_start(n,newer,1160);
 CHECK(b.find(n,newer)->attempts==1&&!b.find(n,newer)->done);
 CHECK(b.decision(n,newer,1509)==Decision::Delay);CHECK(b.begin(n,newer,1510));
 b.parse_start(n,newer,1511);CHECK(b.begin(n,newer,1861));
 CHECK(b.decision(n,newer,2211)==Decision::Exhausted);
 // Late natural parse can still recover without forcing extra reloads.
 CHECK(b.parse_success(n,newer,2300)==439);CHECK(b.decision(n,newer,2300)==Decision::Done);
 // Same address, changed group identity cannot inherit the prior successful stamp.
 Identity reused=n;reused.groups++;
 CHECK(b.decision(reused,newer,2300)==Decision::Ready);
 CHECK(b.begin(reused,newer,2300));b.parse_start(reused,newer,2303);
 CHECK(b.parse_success(reused,newer,2310)==10);
 CHECK(q.observe(cell,newer,2311,Scan::Complete));CHECK(q.pending()==0);
 CHECK(q.expire(200000)==0);CHECK(q.cells.at(cell).rev==newer); // journal persists for natural stream
 // Inactive and failed work expire, but completed work never increments expiry.
 r=q.begin();q.publish(cell,r,3000,70,72);q.publish(cell+1,r,3000,71,73);
 CHECK(q.cells.at(cell).low==70&&q.cells.at(cell).high==92);
 CHECK(!q.observe(cell,r,3001,Scan::Inactive));CHECK(q.due(3002).size()==1);
 CHECK(q.observe(cell+1,r,3003,Scan::Deferred));CHECK(q.pending()==1);
 CHECK(q.expire(3000+Lifetime-1)==0);CHECK(q.expire(3000+Lifetime)==1);
 CHECK(q.pending()==0&&q.expire(999999)==0);
 // World reset retains monotonically increasing revisions: no ABA on late callback.
 const auto old=q.revision;q.clear();b.clear();CHECK(q.begin()>old&&q.pending()==0&&b.items.empty());
 // Bounded book: refuse rather than evict an active success and accidentally loop.
 for(size_t i=0;i<MaxTickets;i++)CHECK(b.decision({0x10000+i,0x20000,cell,0,1},old,1)==Decision::Ready);
 CHECK(b.decision({0x999999,0x20000,cell,0,1},old,1)==Decision::Full);
 b.prune(q);CHECK(b.items.empty());
 // Latest revision wins and a continuous burst cannot defer indefinitely.
 Queue q5;auto a=q5.begin();q5.publish(1,a,1000,1,2,150);CHECK(q5.due(1149).empty());
 q5.publish(1,q5.begin(),1110,0,3,150);CHECK(q5.due(1259).empty());CHECK(q5.due(1260).size()==1);
 q5.publish(1,q5.begin(),1490,0,3,150);CHECK(q5.due(1500).size()==1);
 q5.publish(1,q5.begin(),1491,-10000,10000);CHECK(q5.due(1491).size()==1);
 std::puts("PASS queue: coalescing, completion, native retry, failed parse, ABA identity, expiry, reset, bounds");
}
