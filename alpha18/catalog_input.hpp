#pragma once
#include "construction_wire.hpp"
#include <deque>
namespace construction {
// Read-only catalog inputs are queued separately from the scene lane. No
// retransmission of an acknowledged/ambiguous command. Only adjacent scroll
// commands coalesce; search, category, favorite, selection remain ordered.
struct CatalogInput {
 struct Item{int op=None,arg=0;};
 std::deque<Item> items;
 void clear(){items.clear();}
 bool push(int op,int arg=0){
  if(op==None)return true;
  if(op==SearchStep&&!items.empty()&&items.back().op==op){
   items.back().arg=std::clamp(items.back().arg+arg,-24,24);
   if(!items.back().arg)items.pop_back();
   return true;
  }
  if(items.size()>=48)return false;
  items.push_back({op,arg});return true;
 }
 Item front()const{return items.empty()?Item{}:items.front();}
 void pop(){if(!items.empty())items.pop_front();}
};
// These are the pixel coordinates of the existing Lua DrawText panel.
// Keep buttons on the left; the right hand side is the 3D world preview.
inline CatalogInput::Item catalog_click(int x,int y){
 if(x<32||x>=600||y<86)return {};
 if(y<110)return {SearchCategory,x<300?-1:1};
 if(y<134)return {SearchCategory,x<115?101:x<215?102:x<315?103:x<405?104:x<505?115:116};
 if(y>=158&&y<350)return {CatalogHighlight,1+(y-158)/24};
 if(y>=374&&y<398)return {x<300?SearchSelect:CatalogFavorite,0};
 return {};
}
inline const char* reason_text(int r){
 switch(r){case 0:return "ok";case 1:return "history_empty_or_changed";case 2:return "no_verified_target";case 3:return "save_refused";case 4:return "owned_target_changed";case 5:return "capacity";case 7:return "bridge_resumed";case 8:return "exception_or_removal_failed";case 9:return "condition_refused";case 10:return "line_requires_fence_or_straight_path_and_no_group";case 11:return "preview_not_ready";case 12:return "too_close_to_player";case 13:return "catalog_open";case 14:return "path_bounds_unavailable_or_changed";case 15:return "group_selection_or_ground_unavailable";case 16:return "planting_requires_tree_or_bush";default:return "unknown";}
}
inline const char* preview_reason(int r){
 switch(r){case 0:return "ready_or_hidden";case 1:return "no_verified_ground";case 2:return "no_valid_poses";case 3:return "ghost_entity_missing";case 4:return "ghost_exception";case 5:return "coalescing_model_change";default:return "unknown";}
}
}
