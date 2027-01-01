#pragma once
#include <vector>
#include <cstdint>
#include <cstddef>
namespace unified {
enum class Domain { Terrain, Scene };
struct Entry {
 Domain domain=Domain::Terrain;
 unsigned id=0;
 bool operator==(const Entry&b)const{return domain==b.domain&&id==b.id;}
};
class History {
 std::vector<Entry> undo_,redo_;
 bool blocked_=false;
public:
 static constexpr std::size_t Limit=256;
 bool blocked()const{return blocked_;}
 void block(){blocked_=true;}
 void clear(){undo_.clear();redo_.clear();blocked_=false;}
 std::size_t undo_size()const{return undo_.size();}
 std::size_t redo_size()const{return redo_.size();}
 Entry top(bool redo)const{auto&s=redo?redo_:undo_;return s.empty()?Entry{}:s.back();}
 // Only confirmed, nonzero receipts enter the timeline. Repeated segments of
 // a single held terrain stroke share the same id.
 bool record(Entry e){
  if(blocked_||!e.id)return false;
  if(!undo_.empty()&&undo_.back()==e)return true;
  redo_.clear();undo_.push_back(e);
  if(undo_.size()>Limit)undo_.erase(undo_.begin());
  return true;
 }
 bool finish(bool redo,Entry e){
  if(blocked_||!e.id||!(top(redo)==e))return false;
  auto&from=redo?redo_:undo_;auto&to=redo?undo_:redo_;
  from.pop_back();to.push_back(e);return true;
 }
};
}
