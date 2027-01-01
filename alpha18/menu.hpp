#pragma once
#include <algorithm>
namespace menu {
inline int hit(double x,double y){
 if(!(x>=0&&x<1&&y>=0&&y<1))return -1;
 return int(x*3)+3*int(y*5);
}
inline int screen_hit(double x,double y,int w,int h){
 const int right=std::min(w-16,616)-8,bottom=std::min(h-4,252)-7;
 if(right<=24||bottom<=55)return -1;
 return hit((x*w-24)/(right-24),(y*h-55)/(bottom-55));
}
inline bool screen_panel(double x,double y,int w,int h){return x*w>=16&&x*w<std::min(w-16,616)&&y*h>=16&&y*h<std::min(h-4,252);}
inline const wchar_t* label(int page,int i){
 static const wchar_t* const rows[][15]={
 {L"Рельеф",L"Строительство",L"Отменить всё",L"Поднять",L"Опустить",L"Выровнять",L"Сгладить",L"Уклон",L"Сбросить",L"Радиус −",L"Радиус +",L"Взять высоту",L"Отменить",L"Повторить",L"Закрыть меню"},
 {L"Рельеф",L"Строительство",L"Отменить всё",L"Каталог",L"Поставить",L"Перенести",L"Поворот влево",L"Поворот вправо",L"Удалить",L"Сетка",L"Линия забора",L"Снять выбор",L"Отменить",L"Повторить",L"Закрыть меню"},
 {L"Рельеф",L"Строительство",L"Отменить всё",L"Расчистить",L"Восстановить",L"К объектам",L"Радиус −",L"Радиус +",L"Кисть 4 м",L"2 м",L"8 м",L"16 м",L"Отменить",L"Повторить",L"Закрыть меню"}};
 return rows[page][i];
}
}
