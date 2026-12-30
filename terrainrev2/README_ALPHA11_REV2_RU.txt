ARCHITECT TERRAIN 1.6.2 Alpha 11 Rev2 — диагностика штатной выгрузки меша KCD2 1.5.3
Только для WHGame.dll SHA256 b5c529279c73950b5f53a30b5554f94ebe176a5a551823bfdfd6fd74425148a2.
Мод заменяет только экспериментальный ArchitectTerrainFrameProbe.asi.
Стабильный ArchitectTerrain.asi, Architect, Lua bridge, FreeCam, двери, трава, коллизии и файлы игры не изменяются.
Запись высот, принудительный ResetTerrainVertBuffers, SyncAllJobs и любые вызовы непроверенных функций запрещены.
Четыре наблюдательных vtable-слота Alpha11 временно подменяются и восстанавливаются; это НЕ «нулевая запись в память процесса».
Исходные engine callbacks вызываются с неизменными аргументами. Вызовов функций движка вне этих callbacks нет.

1. Закрой игру. Распакуй исходный ZIP в Downloads\Architect11Rev2_Source.
2. Запусти Publish_Alpha11_Rev2.ps1. Требуется чистая ветка architect-terrain-alpha11 в локальном репозитории.
   Будет создана architect-terrain-alpha11-rev2; автоматическая сборка terrain-rev2.yml.
3. В Actions дождись Success именно для Architect Terrain Alpha 11 Rev2 Terrain Core Windows x64.
   Скачай Architect-Terrain-1.6.2-Alpha11-Rev2-Win64.zip в Downloads. Не старый Alpha11 и не исходный ZIP.
4. Запусти Install_Alpha11_Rev2.ps1. Проверяет build marker, SHA256 ASI, SHA256 WHGame.dll, делает backup предыдущего ASI и проверяет копию.
5. Запусти игру в оконном или borderless режиме, загрузись в Троски, встань на открытом участке. Ctrl+Alt+Backspace — однократный сеанс до 600 секунд.
6. HUD: выбранный сектор, координаты pass camera, 3D-дистанция до AABB, zoom, effective distance, возраст, курсор сканера.
   Если HUD не появился (оконный композитор), всё равно записывается лог. Первая запись LIVE может быть ещё без frame sample.
7. Улети FreeCam (F6 не перехватывается) от выбранной земли так, чтобы effective distance явно превысила 512 (лучше 650+).
   Оставайся на расстоянии 60–90 секунд, не сворачивай игру. Если age >16 и distance >512, но нет release, продолжи до 2–3 минут.
   Затем вернись к исходному участку, подожди 20–30 секунд. Ctrl+Alt+L — завершить сессию и выгрузить лог, затем закрой игру.
8. Пришли ArchitectTerrainCoreRev2.log из Bin\Win64MasterMasterSteamPGO и свежий kcd.log.
   На второй опыт нужен перезапуск игры. Смена мира/потеря фокуса/переполнение автоматически останавливает сеанс.
9. Для отката установки Restore_ExperimentalASI.ps1 -Backup "полный путь backup из вывода установщика".

HUD reason (снимок перед штатным сканером, не фактический результат ветвления):
PASS_EXCLUDED — особый pass (поля +1/+2/+2D);
SURFACE_DISABLED — проверка видимости поверхности не проходит;
AGE_LE_16 — native exact integer timestamp age <= 16;
DIST_LE_512 — 3D distance * zoom <= 512;
ELIGIBLE_SNAPSHOT — оба условия выполнены, mesh pointers observed;
NO_MESH — оба условия выполнены, но mesh pointers absent in snapshot;
UNKNOWN — недостаточно проверенных данных.
window=1 — вычисленный следующий пакет 32 позиций содержит искомый leaf.
priorAdvance=1 — курсор следующего callback совпал с предполагаемым концом предыдущего пакета,
при том что предыдущий pass/поверхность были подходящими; это косвенная отметка, а не breakpoint на узле.
Раздельно логируются raw, effective, zoom, age, box, pass flags, scan cursor, pass/system XYZ, события освобождения/создания.
Сравнение с Генри: python analyze_rev2.py ArchitectTerrainCoreRev2.log kcd.log
ARCHT8 P из активного Lua bridge даёт координаты игрока, но без общей шкалы времени, поэтому отчёт показывает диапазон отдельно.
Системная камера и pass camera могут совпадать или различаться; название FreeCam не присваивается непроверенным данным.
Сэмплы 4 Hz + окно возможного прохода + следующий callback; отдельные target lifecycle события, глобальные агрегаты.
LIVE каждые 10 секунд: частичное восстановление данных при вылете. Лог в конце сеанса содержит подробные EVENT/UNLOAD.
32 768 ограниченных событий; при переполнении запись останавливается. История адресов не гарантирует идентичность объектов.
Ни одной новой engine hook по сравнению с Alpha11. Не разрешает rebuild даже при ELIGIBLE_SNAPSHOT.
Windows сборка и поведение HUD в KCD2 должны быть проверены пользователем через CI и игровой тест.
