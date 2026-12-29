## Formula Facts (iOS)

<img src="assets/icon.png" alt="App icon" width="128">

**English** · [Magyar](#magyar)

## Introduction

Formula Facts is the native iOS version of the Android app of the same name, built with SwiftUI. It lets you follow Formula 1 results and browse the data of past seasons, drivers, constructors and races. The data comes from the [jolpica-f1](https://github.com/jolpica/jolpica-f1) API, the successor of the Ergast F1 API. The project was also a way to learn iOS development, so it follows common, Apple-recommended approaches where possible.

## Features

- Current driver and constructor standings
- Data of past seasons, constructors and drivers
- Race, sprint and qualifying results
- Notifications 10 minutes before practice, qualifying and race sessions
- Offline mode: previously downloaded data stays available without a connection

User stories:

- The user wants to see the current driver and constructor standings
- The user wants to be notified when the next Grand Prix and its qualifying start
- The user wants to see the latest results to catch up on what they missed
- The user feels nostalgic and wants to look back at the results, drivers and constructors of earlier years

## Screens

| Home | Navigation drawer | Season |
|---|---|---|
| ![Home](assets/home.png) | ![Drawer](assets/drawer.png) | ![Season](assets/season.png) |

| Grand Prix | Driver | Constructor |
|---|---|---|
| ![Grand Prix](assets/grand_prix.png) | ![Driver](assets/driver.png) | ![Constructor](assets/constructor.png) |

## Architecture

MVI-style architecture, split into `Domain`, `Data` and `Presentation` layers (folders within one target). There is no use case layer.

- Every screen has an `@Observable` view model with a `State` struct and an `Action` enum. The view only reads the state and sends events with `send(_:)`.
- Navigation is built on a `Route` enum and `NavigationStack`, handled by `RootView`.
- Dependencies are passed through initializers, without a framework. The `App` struct creates the objects.
- The protocols of the `Domain` layer (repository, notifications, analytics) are implemented by the `Data` layer.

## Networking

`URLSession` and `Codable`, without third-party libraries. `JolpicaClient` makes the requests: it pages through all items, and on a `429 Too Many Requests` response it waits and retries. `JolpicaService` maps the DTOs to domain models.

## Local database

SwiftData. Entities: drivers, constructors, races, race and qualifying results, seasons, and driver and constructor standings. `LocalStore` is a `@ModelActor` that only exposes domain models.

## Repository

`DefaultFormulaOneRepository` returns `AsyncThrowingStream`s: locally stored data appears first, then it is updated if the network response differs. On an error or without a connection the local data stays on screen.

## Notifications

Local notifications (`UserNotifications`). The state of the switches is stored in `UserDefaults`. `NotificationPlanner` calculates the fire times, and since iOS keeps at most 64 pending notifications, it schedules the soonest ones. The schedule is refreshed when the app starts.

## Localization

The texts are in the `Localizable.xcstrings` String Catalog, including plural forms. Only English for now.

## Analytics and Crashlytics

Firebase Analytics records the same events as the Android version: viewing a Grand Prix, season, driver or team, enabling a notification, and a notification arriving. On iOS the last one can only be logged if the app is in the foreground or the user opens the notification. Crashlytics collects crash reports, and a build script uploads the dSYM files.

## Unit tests

Swift Testing. The tests cover, among others, DTO mapping, the network client (with a `URLProtocol` stub), the local database and notification planning. Run them in Xcode with `Cmd+U`.

## Running the app

1. You need Xcode 27 and iOS 26 or later.
2. Create an iOS app in the Firebase console with the project's bundle identifier and download `GoogleService-Info.plist`.
3. Copy it into `Formula Facts/Formula Facts/`. The file is not under version control; `GoogleService-Info.example.plist` shows the required keys.
4. Open `Formula Facts/Formula Facts.xcodeproj` and run it.

---

<a id="magyar"></a>

## Formula Facts (magyarul)

## Bemutatás

A Formula Facts Android alkalmazás natív iOS változata, SwiftUI-ban. Segítségével könnyen követhetők a Formula-1 eredményei, és a korábbi évek, pilóták, csapatok és futamok adatai is megtekinthetők. Az adatok a [jolpica-f1](https://github.com/jolpica/jolpica-f1) API-ból (az Ergast F1 API utódja) származnak. A projekt célja az iOS fejlesztés megismerése is volt, ezért ahol lehetett, az Apple által ajánlott, elterjedt megoldásokat használja.

## Főbb funkciók

- Az egyéni és a konstruktőri pontverseny aktuális állása
- A korábbi szezonok, konstruktőrök és pilóták adatai
- Versenyek, sprintek és időmérők eredményei
- Értesítés a szabadedzések, időmérők és versenyek kezdete előtt 10 perccel
- Offline mód: internetkapcsolat nélkül is elérhetők a korábban letöltött adatok

User story-k:

- A felhasználó az aktuális egyéni és konstruktőri pontverseny állását akarja megnézni
- A felhasználó értesítést szeretne kapni, mikor indul a következő nagydíj és az időmérője
- A felhasználó meg szeretné nézni a legfrissebb eredményeket, hogy tudja, miről maradt le
- A felhasználó nosztalgiázni szeretne, és vissza szeretné nézni a korábbi évek eredményeit, a pilóták és konstruktőrök adatait

## Képernyők

| Főoldal | Navigation drawer | Szezon |
|---|---|---|
| ![Főoldal](assets/home.png) | ![Drawer](assets/drawer.png) | ![Szezon](assets/season.png) |

| Futam | Pilóta | Konstruktőr |
|---|---|---|
| ![Futam](assets/grand_prix.png) | ![Pilóta](assets/driver.png) | ![Konstruktőr](assets/constructor.png) |

## Architektúra

MVI jellegű architektúra, `Domain`, `Data` és `Presentation` rétegekre bontva (egy targeten belül, mappákkal). Use case réteg nincs.

- Minden képernyőnek van egy `@Observable` ViewModelje, benne egy `State` struct és egy `Action` enum. A View csak olvassa az állapotot, és `send(_:)` hívással küld eseményt.
- A navigáció egy `Route` enumra és `NavigationStack`-re épül, a `RootView` kezeli.
- A függőségeket keretrendszer nélkül, konstruktoron keresztül adjuk át. Az objektumokat az `App` struct hozza létre.
- A `Domain` réteg protokolljait (repository, értesítések, analytics) a `Data` réteg valósítja meg.

## Hálózati kommunikáció

`URLSession` és `Codable`, külső könyvtár nélkül. A `JolpicaClient` végzi a kéréseket: lapozva lekéri az összes elemet, és `429 Too Many Requests` válasz esetén vár, majd újrapróbálja. A `JolpicaService` alakítja át a DTO-kat domain modellekre.

## Lokális adatbázis

SwiftData. Entitások: pilóták, konstruktőrök, futamok, verseny- és időmérő-eredmények, szezonok, valamint az egyéni és konstruktőri pontok. A `LocalStore` egy `@ModelActor`, amely kifelé csak domain modelleket ad.

## Repository

A `DefaultFormulaOneRepository` `AsyncThrowingStream`-et ad vissza: először a helyben tárolt adat jelenik meg, majd a hálózati válasz után frissül, ha eltér. Hiba vagy kapcsolat hiánya esetén a helyi adat marad a képernyőn.

## Értesítések

Helyi értesítések (`UserNotifications`). A kapcsolók állapota `UserDefaults`-ban van. A `NotificationPlanner` számolja ki az időpontokat, és mivel iOS-en legfeljebb 64 értesítés várakozhat, a legközelebbieket ütemezi. Az ütemezés az alkalmazás indításakor frissül.

## Lokalizáció

A szövegek a `Localizable.xcstrings` String Catalogban vannak, a többes számú alakokkal együtt. Jelenleg csak angol nyelven.

## Analytics és Crashlytics

A Firebase Analytics ugyanazokat az eseményeket rögzíti, mint az Android változat: futam, szezon, pilóta és csapat megtekintése, értesítés bekapcsolása és megérkezése. Utóbbi iOS-en csak akkor naplózható, ha az alkalmazás előtérben van, vagy a felhasználó megnyitja az értesítést. A hibajelentéseket a Crashlytics gyűjti, a dSYM fájlokat egy build script tölti fel.

## Unit tesztelés

Swift Testing. Tesztelt részek többek között a DTO-k leképezése, a hálózati kliens (`URLProtocol` stubbal), a lokális adatbázis és az értesítések tervezése. Futtatás Xcode-ban: `Cmd+U`.

## Futtatás

1. Xcode 27 és iOS 26 vagy újabb szükséges.
2. A Firebase konzolban hozz létre egy iOS alkalmazást a projekt bundle azonosítójával, és töltsd le a `GoogleService-Info.plist` fájlt.
3. Másold a `Formula Facts/Formula Facts/` mappába. A fájl nincs verziókezelve, a szükséges kulcsokat a `GoogleService-Info.example.plist` mutatja.
4. Nyisd meg a `Formula Facts/Formula Facts.xcodeproj` projektet, és indítsd el.
