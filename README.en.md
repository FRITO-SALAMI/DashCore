<div align="center">
  <a href="https://dashapk.vercel.app/"><img src="docs/assets/compartir-1212.png" alt="Dashcore Car on an Android car radio" width="100%"></a>
  <br><br>
  <a href="https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-1.12.15-arm32.apk"><img src="https://img.shields.io/badge/DOWNLOAD_FOR_MY_RADIO-32--BIT-08b9ca?style=for-the-badge&amp;logo=android&amp;logoColor=white" alt="Download Dashcore Car, 32-bit" height="42"></a>
  <br><br>
  <a href="README.md">Español</a> · <b>English</b>
</div>

**Dashcore Car** turns your car's Android screen into a real dashboard: speed, music, offline maps, engine data and your own car in 3D. **The whole installer is 1.76 MB**, smaller than a photo from your phone, and every style is free. It is built for head units with 1 GB of RAM or less. If you don't like it, remove it and your radio stays as it was.

## New in 1.12.15

- **Much smoother.** Panels, backgrounds and dials are painted once and reused. In our measurements, drawing the dashboard costs almost half of what it did in 1.12.14, also on head units with little memory.
- **The map glides** instead of moving in small steps, and large maps use less memory on regular units.
- **Startup scenes that match their background.** Your car takes the light of each scene: sunset, neon or the garage lamps.
- **Workshop tests over OBD2:** inspection readiness, self-tests, modules and their codes, fuel mixture, battery and alternator, acceleration and braking, VIN, sensor recording and a console. They only read. What you see depends on your car and adapter.
- **Real finishes for the panels:** glass with a light edge, new Mirror and Frosted, and better carbon, wood, aluminum, leather and marble.
- **New sign-in screen.** The account is still optional.
- **Four new wallpapers:** Carbon, Smoke, Titanium and City in the rain.
- **DashCore Link 1.5.1** tells you on the screen when a new version is out.
- **Smaller installers.** The one for the radio goes from 2.00 to 1.76 MB.
- Some of the new texts are in Spanish for now.

![Startup scenes](docs/assets/arranques-1215.webp)

| Workshop tests, with sample data | New wallpapers |
|:---|:---|
| ![Workshop tests](docs/assets/pruebas-1215.webp) | ![New wallpapers](docs/assets/fondos-1215.webp) |

## What it does

| | |
|---|---|
| 🧭 **Offline maps** | 83 countries split into regions. Search, plan a route and follow it without Internet, in 2D or 3D. The route takes the color of your style. |
| 🗣️ **Voice guidance** | Turns, roundabouts, speed cameras, stop signs and tolls, with recorded voices in Spanish, English, French, German and Portuguese. |
| 📻 **Internet radio** | Stations sorted by distance, with frequency, current song and favorites. |
| 🎵 **Your music** | Follows whatever is playing: Bluetooth, Android Auto or the apps on the unit. USB drives get their own player. |
| ⏱️ **Speed and engine** | Speed by GPS. With an OBD2 adapter, also temperature, voltage and RPM. |
| 🔧 **Diagnostics** | Reads trouble codes and explains 119 of them offline, with read-only workshop tests and a report. |
| 🛞 **Tire pressure** | With a USB or Bluetooth TPMS receiver, next to each wheel. |
| ↕️ **Air suspension** | Raise or lower each corner over Bluetooth, from a panel in any style. *In testing.* |
| 🌗 **Day and night** | Light, dark or automatic by the time, and a screen brightness schedule. |
| 📻 **Made for head units** | Opens as the home screen, talks to the most common radio families and works with the Android Auto or CarPlay receiver of your unit. |
| 🎨 **Edit everything** | More than 30 free styles, landscape or portrait. Move, resize and recolor widgets, player, map, backgrounds and fonts. |
| 🚗 **Your car** | 224 vehicles with a full 360° turn. Change paint, finish, windows and wheels. The library loads online and you download only yours. |
| 🏍️ **Motorcycles** | Editable dashboards: trips, chain and oil care, compass and shift lights. |
| 🔔 **Speed alert** | Sounds over 120 km/h, or when the engine reaches 94 °C. You set the limits. |
| 🧰 **Vehicle care** | Reminders for oil, filters, plugs, brakes, tires and more, by distance or time. |
| 📱 **[DashCore Link](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-Link-1.5.1.apk)** | The free phone app: finds your parked car, controls the radio, keeps the maintenance and shows your phone on the radio. With CONTROL CAR it also locks the radio from afar. Encrypted, with no account. |
| 🏆 **DashLeague** | An optional driver ranking based on the distance you cover. |
| 🌍 **7 languages** | Spanish, English, Portuguese, French, Italian, German and Russian. |

<table>
<tr><td width="33%"><img src="assets/detalles/mapa.webp" alt="Map detail"></td><td width="33%"><img src="assets/detalles/vehiculo.webp" alt="Car detail"></td><td width="33%"><img src="assets/detalles/graficas.webp" alt="Live graph detail"></td></tr>
</table>

## Install

1. Download the **[32-bit APK](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-1.12.15-arm32.apk)**, the one most Chinese head units use. If Android says it is not compatible, try the [64-bit APK](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-1.12.15-arm64.apk).
2. Open it on the head unit and allow installing from that source.
3. Follow the setup: language, car, and GPS or OBD2.
4. Set Dashcore Car as the home screen.

### Add your phone

1. Install **[DashCore Link](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.15/DashCore-Link-1.5.1.apk)** on your Android 7+ phone.
2. Put both on the same Wi-Fi; your phone's hotspot works. Open **My car** on the phone.
3. On the radio, open **Vehicle care → Edit from the phone → Connect** and accept the matching code. It is only done once.
4. In **Parked**, turn on **Save with the app closed**. When you come back, tap **Take me to my car** and follow the arrow.

Tap any **?** in the app for tips.

### If Android warns you

Apps downloaded outside Google Play often get a Play Protect warning. Dashcore Car can also ask for **notification access**, which it uses to show and control music from other apps, and [Google blocks that combination in some countries](https://developers.google.com/android/play-protect/warning-dev-guidance?hl=es-419). It only looks at media player notifications and does not store or send the rest.

It asks for location (map, speed, weather), Bluetooth (OBD2, tire sensors, air suspension), music and files (USB drive, photos) and notifications (reminders). It asks for the camera only if you add one in 360° cameras, and to draw over other apps for the home screen, windows and theft mode. It does **not** ask for SMS, calls, contacts, microphone, accessibility or root.

If Play Protect offers to scan the app, accept. If it blocks the install, keep Play Protect on and [send us a photo of the warning](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose).

Requires **Android 6.0 or newer**. To update, install the new version over the old one. Only download Dashcore Car from this repository or from [dashapk.vercel.app](https://dashapk.vercel.app/).

[Report a problem, suggest an idea or tell us if your radio works](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose). Like it? Leave a ⭐.

---

Maps © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). Weather by [Open-Meteo](https://open-meteo.com/). [Third-party notices](THIRD_PARTY_NOTICES.md) · [License](LICENSE)

