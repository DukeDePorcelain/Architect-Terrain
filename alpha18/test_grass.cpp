#include "menu.hpp"
#include "grass_core.hpp"
#include <cstdio>
#include <cstdlib>
#define CHECK(v) do{if(!(v)){std::fprintf(stderr,"FAIL line %d: %s\n",__LINE__,#v);std::abort();}}while(0)
int main(){
 for(int j=0;j<3;j++)for(int i=0;i<menu::rows(j)*3;i++){CHECK(menu::hit((i%3+.5)/3,(i/3+.5)/menu::rows(j),j)==i);CHECK(*menu::label(j,i));}CHECK(menu::hit(1,0)==-1);
 using namespace grass;
 Wire house{Building,20000,20000,10000,3000,6000,1571};
 Wire paint{Hide,20000,20000,10000,10000,10000,0};
 Wire restore=paint;restore[0]=Restore;
 CHECK(valid(house)&&valid(paint)&&valid(restore));Wire bad=paint;bad[4]=17000;CHECK(!valid(bad));
 Mask h(house);
 CHECK(h.contains(25.8,20,10)&&!h.contains(20,25.8,10)&&!h.contains(20,20,15));
 CHECK(hidden({Mask(paint)},28,20,10));
 CHECK(!hidden({Mask(paint),Mask(restore)},28,20,10));
 CHECK(hidden({Mask(restore),h},20,20,10)); // manual restore never unmasks house
 auto old=index({house,paint}),next=index({restore});
 auto delta=changed(old,next);CHECK(!delta.empty()&&changed(old,old).empty());
 CHECK(changed(index({}),index({house}))==changed(index({house}),index({})));
 auto moved=house;moved[1]=100000;auto moveDelta=changed(index({house}),index({moved}));
 CHECK(moveDelta.count(1*256+1)&&moveDelta.count(6*256+1));
 CHECK(eligible("objects/natural/vegetation/grass/grass_groups/grass_a.cgf"));
 CHECK(eligible("objects/natural/vegetation/bushes/corylus/corylus_small_a.cgf"));
 CHECK(!eligible("objects/natural/vegetation/bushes/corylus/corylus_a.cgf"));
 CHECK(!eligible("objects/natural/vegetation/trees/grass_a.cgf"));
 CHECK(!eligible("objects/manmade/grass/grass_a.cgf"));
 Receiver rx;CHECK(!rx.batch(1,5,1,{house,house,house,house}));
 CHECK(rx.batch(1,5,0,{house,house,house,house})&&!rx.done()&&rx.offset()==4);
 CHECK(!rx.batch(1,5,0,{house,house,house,house}));
 CHECK(!rx.batch(1,5,4,{bad}));
 CHECK(rx.batch(1,5,4,{paint})&&rx.done()&&rx.rows().size()==5);
 CHECK(rx.batch(2,0,0,{})&&rx.done()&&rx.rows().empty());
 CHECK(!rx.batch(1,0,0,{}));
 CHECK(rx.batch(3,5,0,{house,house,house,house})&&!rx.done());
 CHECK(rx.batch(4,1,0,{restore})&&rx.done()&&rx.rows()[0]==restore);
 std::puts("PASS: rotated footprint, overlapping discs and automatic priority, moved/deleted cell diff, strict grass/shrub allowlist, snapshot staging/revision/bounds");
}
