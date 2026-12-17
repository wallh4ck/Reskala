# Сборка Reskala для TrollStore

Проект предназначен для **iOS 16+**. SwiftData заменён локальным Codable/JSON-хранилищем, поэтому iOS 17 и полный Xcode не требуются.

## Локальная сборка на этом Mac

Все инструменты уже находятся в `~/Projects/Tooling`:

- Swift 5.8.1 toolchain;
- iPhoneOS 16.5 SDK;
- `ldid` для ad-hoc подписи;
- системные `sips` и `zip`.

Сборка одной командой:

```sh
cd ~/Projects/Apps/Reskala
./Scripts/build-trollstore-ipa.sh
```

Результат:

```text
build/Reskala-TrollStore.ipa
```

Скрипт компилирует Release-исполняемый файл arm64 с минимальной iOS 16.0, добавляет `Info.plist` и иконки, подписывает его ad-hoc и упаковывает `Payload/Reskala.app`. Apple ID, сертификат разработчика и provisioning profile не используются.

## Установка

1. Скопируйте IPA на iPhone.
2. Откройте его через Files/другой файловый менеджер.
3. Выберите **Share → TrollStore → Install**.

Для автоматической установки через `trollstorehelper install ...` нужен root SSH. Ограничение бесплатной подписи в 7 дней через TrollStore не действует.
