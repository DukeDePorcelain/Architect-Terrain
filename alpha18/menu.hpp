#pragma once
#include <algorithm>
namespace menu {
inline constexpr int rows(int page){return page==1?8:page==3?7:page==2?5:6;}
inline int bottom(int h,int page){return std::min(h-4,page==1?372:page==3?332:page==2?252:292);}
inline int hit(double x,double y,int page=0){
 if(!(x>=0&&x<1&&y>=0&&y<1))return -1;
 return int(x*3)+3*int(y*rows(page));
}
inline int screen_hit(double x,double y,int w,int h,int page=0){
 const int right=std::min(w-16,616)-8,b=bottom(h,page)-7;
 if(right<=24||b<=55)return -1;
 return hit((x*w-24)/(right-24),(y*h-55)/(b-55),page);
}
inline bool screen_panel(double x,double y,int w,int h,int page=0){return x*w>=16&&x*w<std::min(w-16,616)&&y*h>=16&&y*h<bottom(h,page);}
inline const wchar_t* label(int page,int i){
 static const wchar_t* const labels[][24]={
 {L"Рельеф",L"Строительство",L"Отменить всё",L"Поднять",L"Опустить",L"Выровнять",L"Сгладить",L"Уклон",L"Сбросить",L"Радиус −",L"Радиус +",L"Взять высоту",L"Отменить",L"Повторить",L"Закрыть меню",L"Сила −",L"Сила +",L"Покрытия"},
 {L"Рельеф",L"Строительство",L"Отменить всё",L"Каталог",L"Поставить",L"Перенести",L"Поворот влево",L"Поворот вправо",L"Удалить",L"Сетка",L"Линия / тропа",L"Снять выбор",L"Отменить",L"Повторить",L"Закрыть меню",L"Высота −",L"Высота +",L"Копировать",L"Выбрать группу",L"Копировать группу",L"Перенести группу",L"Посадка 3/5/7",L"Радиус посадки −",L"Радиус посадки +"},
 {L"Рельеф",L"Строительство",L"Отменить всё",L"Расчистить",L"Восстановить",L"К объектам",L"Радиус −",L"Радиус +",L"Кисть 4 м",L"2 м",L"8 м",L"16 м",L"Отменить",L"Повторить",L"Закрыть меню"},
 {L"Рельеф",L"Строительство",L"Отменить всё",L"",L"",L"",L"",L"",L"",L"Назад",L"Далее",L"Пипетка",L"Отменить",L"Повторить",L"Закрыть меню",L"Радиус −",L"Радиус +",L"Все / локальные",L"Интенсивность −",L"Интенсивность +",L"Сохранить рельеф"}};
 return page>=0&&page<4&&i>=0&&i<rows(page)*3?labels[page][i]:L"";
}
}
