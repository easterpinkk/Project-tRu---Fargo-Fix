# ProjectRu - Fargo Fix

![ProjectRu - Fargo Fix](art/promo-banner.png)

**Русский перевод Fargo’s Souls 2.0 вместе с Project tRU.**

[Исходники](https://github.com/easterpinkk/Project-tRu---Fargo-Fix) · [Сообщить об ошибке](https://github.com/easterpinkk/Project-tRu---Fargo-Fix/issues)

Неофициальный патч совместимости для Terraria / tModLoader. Отключает устаревшую
интеграцию Fargo’s внутри Project tRU, оставляя встроенную русскую локализацию
Fargo’s и переводы остальных модов от Project tRU.

Ранее мод назывался **Project tRU: Fargo Bypass**. Внутреннее имя
`ProjectTRUFargoBypass` сохранено для обновления существующей установки.

## Установка

1. Включите **Project tRU**, **Fargo’s Souls** и **Fargo’s Mutant** с зависимостями.
2. Установите **ProjectRu - Fargo Fix** и включите его в списке модов.
   При ручной установке поместите `ProjectTRUFargoBypass.tmod` в папку
   `My Games/Terraria/tModLoader/Mods` в ваших документах.
3. Перезагрузите моды. Для встроенной русской локализации выберите русский язык игры.

Для удаления отключите патч и перезагрузите моды.

## Совместимость

| Компонент | Проверенная версия |
| --- | --- |
| Terraria | 1.4.4.9 |
| tModLoader | 2026.10.3.1, stable |
| Project tRU (`CalamityRuTranslate`) | 3.2.1.157 |
| Fargo’s Souls | 2.0.0.2 |
| Fargo’s Mutant | 3.4.0.1 |

Fargo’s Mutant и зависимости этих модов должны быть включены. Патч использует
внутренние методы Project tRU; после его обновления совместимость нужно проверить
повторно. Если Project tRU отключён, патч остаётся неактивным.

В версии 1.0 проведены серверные проверки загрузки, фильтрации интеграции,
русской локализации, сохранения интеграции Calamity и удаления перехватов.
Их журнал — `verification.txt`. Он относится к версии 1.0 и не заменяет проверку
полного игрового клиента или сетевой сессии.

Для версии 1.0.1 дополнительно проверена серверная загрузка актуальной связки
из таблицы: патч активируется, исключает 21 старый класс интеграции, загрузка
модов завершается. Журнал — `verification-1.0.1.txt`. Без патча эта связка тоже
проходит серверную загрузку; такой тест не проверяет возможный конфликт интерфейса
на клиенте. Проверка полного клиента после переименования ещё требуется.

## Как работает

- Загружается до Project tRU и исключает устаревшие классы интеграции Fargo’s.
- Скрывает Fargo’s только от внутренних проверок Project tRU.
- Блокирует файлы перевода Fargo’s из Project tRU, сохраняя встроенный перевод.
- Удаляет перехваты при выгрузке.

Файлы Project tRU, Fargo’s, миры и персонажи не изменяются. В манифесте указан
`side = NoSync`: tModLoader не требует одинаковой установки патча у всех игроков.
Полноценная проверка мультиплеера отдельно не проводилась.

## Сборка

Нужны установленный tModLoader и .NET SDK, поддерживающий .NET 8.
Скопируйте исходники в `ModSources/ProjectTRUFargoBypass`, затем откройте
**Workshop → Develop Mods → Build + Reload** в tModLoader.

Для сборки из произвольной папки укажите путь к установленному tModLoader:

```powershell
dotnet build .\ProjectTRUFargoBypass.csproj -p:TModLoaderPath="E:\steam\steamapps\common\tModLoader"
```

Сторонние бинарники и ресурсы не включены в этот репозиторий.

## Сообщить об ошибке

Создайте issue в репозитории и укажите версии tModLoader, Project tRU и Fargo’s,
список модов, описание проблемы и соответствующий фрагмент `client.log`.
Удалите личные данные, которые не относятся к проблеме.

Материалы для анонса находятся в [docs/PROMOTION.md](docs/PROMOTION.md).
История изменений — [CHANGELOG.md](CHANGELOG.md).

## English

**Use Project tRU with Fargo’s Souls 2.0 and keep Fargo’s built-in Russian localization.**

This unofficial compatibility patch disables Project tRU’s outdated Fargo
integration and translation files, preserving Fargo’s native Russian localization
and Project tRU translations for other mods.

Enable alongside Project tRU, Fargo’s Souls, Fargo’s Mutant and their dependencies,
then reload mods. Disable the patch and reload to uninstall.

Tested combination: Terraria 1.4.4.9, tModLoader 2026.10.3.1, Project tRU
3.2.1.157 and Fargo’s Souls 2.0.0.2. Other versions require verification, especially
after Project tRU updates. Full multiplayer testing has not been performed.
The internal ID remains `ProjectTRUFargoBypass` for existing installations.

Independent community patch, not an official release by the Project tRU, Fargo’s,
Terraria or tModLoader teams. All third-party mod names belong to their authors.
