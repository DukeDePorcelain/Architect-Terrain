#pragma once
#include <string_view>
namespace architect_cleanup {
inline bool eligible(std::string_view p) {
    constexpr std::string_view root="objects/natural/vegetation/";
    if(p.size()<root.size()+4 || p.substr(0,root.size())!=root || p.substr(p.size()-4)!=".cgf") return false;
    auto leaf=p.substr(p.find_last_of('/')+1);
    if(p.find("/grass/")!=p.npos && (p.find("/grass/grass_groups/")!=p.npos || p.find("/grass/edge_grass/")!=p.npos || leaf.find("grass")!=p.npos || leaf.find("phleum_pratense")!=p.npos)) return true;
    constexpr std::string_view field="objects/natural/vegetation/field/plants/";
    if(p.substr(0,field.size())!=field || p.substr(field.size()).find('/')!=p.npos) return false;
    constexpr std::string_view allowed[]={"veronica_a.cgf","artemisia.cgf","artemisia_b.cgf","euphrasia_rostkoviana.cgf","dispacus_fullonum.cgf","cichorium_intybus.cgf","phleum_pratense.cgf","matricaria_chamomilla.cgf","salvia_officinalis.cgf","lychnis.cgf","rumex_acetosa.cgf","hypericum_perforatum.cgf","ruta_graveolens.cgf","plantago_a.cgf","atropa_belladonna.cgf","lamiaceae.cgf","calendula_officinalis.cgf","sanguisorba_officinalis.cgf","stellaria.cgf","cirsium.cgf","centaurea_cyanus.cgf"};
    for(auto name:allowed) if(leaf==name) return true;
    return false;
}
}
