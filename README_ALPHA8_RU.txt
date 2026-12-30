Architect Terrain 1.6.2 Alpha 8 — Lua Bridge / Batch API
KCD2 1.5.3 Windows x64, только чтение ландшафта.

База: Rev.4 в игре: 53/53 верификаций, 105/105 обновлений окна,
1525 запросов в последнем агрегате, SEAM=0, три seam_hits,
max_query_ms=0.748. Это подтверждает предыдущую сборку, не Alpha 8.

НОВОЕ
- AT_GetApiVersion() -> 0x00020000; старые три экспорта сохраняются.
- AT_GetHeights(ATXY*, count, double*) 1..128 точек, до 32
  подтверждённых секторов в одном батче. Одна повторная верификация
  всех затронутых копий, выходной массив не изменяется на ошибке.
  Не вызывает функции движка. Данные не атомарны относительно стриминга.
- Отдельный мод Mods/architectterrainbridge. Не заменяет architect.pak,
  не перехватывает его функции и не использует CVars.
  System.LogAlways отправляет ограниченные сообщения ARCHT8 в kcd.log.
  ASI читает только новые строки, сначала ищет kcd.log рядом с корнем
  игры по пути EXE, затем в рабочем каталоге. Без engine hooks.
- PLAYER Z: Lua читает player:GetWorldPos() и уровень через существующий
  Architect:level(). ASI сравнивает Z персонажа с собственной высотой
  в той же точке. Разница не обязательно ошибка (полы, поза, склоны);
  для независимой проверки нужно стоять на открытой земле.
- Двусторонний канал экспериментальный: если Lua io.open доступен,
  читает собственные файлы ArchitectTerrainBridge.session.txt и
  ArchitectTerrainBridge.response.txt (рабочий каталог игры).
  Lua RequestHeights(points, callback) отправляет до 32 точек через лог.
  Ответ асинхронно читается и проверяется по сессии, номеру, статусу
  и количеству. Время ожидания ~8 секунд. Без io.open работает только
  односторонняя телеметрия PLAYER Z; Lua не получает ответ.
  Файлы содержат только диагностические данные мода, не изменяют PAK.
  Ответы не предназначены для немедленного размещения объектов.
  Запаздывание/буферизация игрового лога и доступность Lua io в KCD2
  ещё не подтверждены. Не гарантируется отслеживание ротации лога того
  же размера или перезагрузки с теми же адресами между проверками.
- Overlay: вместо всего окна передаёт ограничивающий прямоугольник
  панели, перекрестия и видимых точек кольца (+ запас, округление 64px).
  Большое кольцо может занимать весь экран. Новые поля surface, bytes,
  render_ms. Не меняет рабочую математическую модель Rev.4.
- Троски, LOD0, точная сборка WHGame.dll. Нет масок, записи в рельеф,
  вызовов функций движка, новых CVars, изменений камеры/коллизий/дверей.

СБОРКА
Workflow Architect Terrain Windows x64, branch architect-terrain-alpha8,
artifact Architect-Terrain-1.6.2-Alpha8-Win64.
GitHub Actions собирает ASI, запускает три CTest и создаёт отдельный
PAK. В архиве должны быть build/Release/ArchitectTerrain.asi и
mod/architectterrainbridge/{mod.manifest,Data/architectterrainbridge.pak}.

УСТАНОВКА
1. Закрой KCD2. Сохрани Rev.4 ASI вне загружаемой папки.
2. Замени только ArchitectTerrain.asi в Bin/Win64MasterMasterSteamPGO.
3. Скопируй папку mod/architectterrainbridge целиком в <корень KCD2>/Mods.
   В итоге Mods/architectterrainbridge/mod.manifest и Data/...
   НЕ заменяй Mods/architect и НЕ удаляй ArchitectGrass.
   Если используешь собственный mod_order.txt/менеджер, добавь отдельно
   architectterrainbridge после architect (не перезаписывай список).
4. Запусти игру (borderless), загрузи Троски, подожди 3–5 сек.
5. Стоя на открытом грунте, включи Ctrl+Alt+T. Проверь кольцо, радиус,
   FreeCam; выйди из режима, постой на склоне. Перезагрузи сохранение.
6. Отправь свежие ArchitectTerrain.log и kcd.log.
   Ищем: Alpha 8, LUA BRIDGE, PLAYER Z, LUA BATCH, OVERLAY surface,
   PREVIEW METRICS; в kcd.log — Alpha 8 additive Lua bridge ready,
   ARCHT8 P и, при доступном io, ARCHT8 Q и Lua reply status.
7. Откат: закрыть игру, вернуть Rev.4 ASI, убрать только новый отдельный
   Mods/architectterrainbridge. Два файла ArchitectTerrainBridge.*.txt
   и временные .tmp — собственные данные бриджа, можно удалить.
   Никаких изменений сохранений или оригинальных PAK.

Lua API (асинхронно, только после загрузки карты):
ArchitectTerrainBridge:RequestHeights(
  {{x=2023.849,y=1864.196},{x=2024,y=1864}},
  function(status,z)
    if status==0 then System.LogAlways(tostring(z[1])) end
  end
)
Возвращает true при постановке запроса, false,reason при отказе;
callback(status, array) после совпадающего ответа/таймаута. Не вызывается
после смены карты/OnGameplayStarted. Без io.open возвращает NO_REPLY_CHANNEL.
Использует только штатные System.LogAlways, Script.SetTimerForFunction,
UIAction.RegisterEventSystemListener и уже существующий Architect:level.
Файловый ответ и автоинициализация отдельного мода должны пройти живой тест.
