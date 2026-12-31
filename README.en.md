<div align="center">
  <a href="https://dashapk.vercel.app/"><img src="docs/assets/compartir-1212.png" alt="Dashcore Car on an Android car radio" width="100%"></a>
  <br><br>
  <a href="https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.13/DashCore-1.12.13-arm32.apk"><img src="https://img.shields.io/badge/DOWNLOAD_FOR_MY_RADIO-32--BIT-08b9ca?style=for-the-badge&amp;logo=android&amp;logoColor=white" alt="Download Dashcore Car, 32-bit" height="42"></a>
  <br><br>
  <a href="README.md">Español</a> · <b>English</b>
</div>

**Dashcore Car** turns your car's Android screen into a real dashboard: speed, music, offline maps, engine data and your own car in 3D. **The whole installer is 1.93 MB**, smaller than a photo from your phone, and every style is free. It is built for head units with 1 GB of RAM or less. If you don't like it, remove it and your radio stays as it was.

## New in 1.12.13

- **224 vehicles in 3D.** Twenty-three join the library: Seat Altea, Volkswagen Golf GTI (Design Vision and Pandem), Beetle 1957 and GRC, Polo 2021, Opel Astra 1998, Astra L and Zafira 2012, Kia Seltos 2021 and 2024, Forte 2022, Sonet and K3 Hatchback, Chevrolet HHR, Cavalier and Aveo 5, Ford Focus RS 2009, Hyundai Grand i10 sedan, Nissan Almera, Peugeot 5008, Renault Kardian and Daewoo Matiz. Eight existing ones were also repaired. They show up without updating the app.
- **Four new styles** in Collections: Avenida, Nocturna, Travesía and Onda. Move, swap, resize or remove every piece.
- **Fuel use** per trip, week and month, from OBD2 or GPS. Turn it on in My garage.
- **360° cameras:** an icon in every style opens your head unit's camera app. It needs a camera kit already installed.
- **Main screen of the radio** is now a single option in Settings that asks for each permission once. The Home button returns to the dashboard as it was.
- Edit widgets in the classic styles too, with nine speed gauges and six music designs.
- Steadier OBD2 reconnection, your own PIDs and Torque Pro .csv lists.
- The new texts are in Spanish for now.

![The four new styles](docs/assets/colecciones-1213.webp)

| Fuel use | Your car on the map |
|:---|:---|
| ![Fuel use](docs/assets/consumo-1213.webp) | ![Hilux](docs/assets/hilux-1212.png) |

## What it does

| | |
|---|---|
| 🧭 **Offline maps** | 83 countries split into regions. Search, plan a route and follow it without Internet, in 2D or 3D. The route takes the color of your style. |
| 🗣️ **Voice guidance** | Turns, roundabouts, speed cameras, stop signs and tolls, with recorded voices in Spanish, English, French, German and Portuguese. |
| 📻 **Internet radio** | Stations sorted by distance, with frequency, current song and favorites. |
| 🎵 **Your music** | Follows whatever is playing: Bluetooth, Android Auto or the apps on the unit. USB drives get their own player. |
| ⏱️ **Speed and engine** | Speed by GPS. With an OBD2 adapter, also temperature, voltage and RPM. |
| 🔧 **Diagnostics** | Reads trouble codes and explains 119 of them offline. |
| 🛞 **Tire pressure** | With a USB or Bluetooth TPMS receiver, next to each wheel. |
| ↕️ **Air suspension** | Raise or lower each corner over Bluetooth, from a panel in any style. *In testing.* |
| 🌗 **Day and night** | Light, dark or automatic by the time, and a screen brightness schedule. |
| 📻 **Made for head units** | Opens as the home screen, talks to the most common radio families and works with the Android Auto or CarPlay receiver of your unit. |
| 🎨 **Edit everything** | 30 free styles, landscape or portrait. Move, resize and recolor widgets, player, map, backgrounds and fonts. |
| 🚗 **Your car** | 224 vehicles with a full 360° turn. Change paint, finish, windows and wheels. The library loads online and you download only yours. |
| 🏍️ **Motorcycles** | Editable dashboards: trips, chain and oil care, compass and shift lights. |
| 🔔 **Speed alert** | Sounds over 120 km/h, or when the engine reaches 94 °C. You set the limits. |
| 🧰 **Vehicle care** | Reminders for oil, filters, plugs, brakes, tires and more, by distance or time. |
| 📱 **[DashCore Link](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.13/DashCore-Link-1.3.0.apk)** | The free phone app: finds your parked car, controls the radio, keeps the maintenance and shows your phone on the radio. Encrypted, with no account. |
| 🏆 **DashLeague** | An optional driver ranking based on the distance you cover. |
| 🌍 **7 languages** | Spanish, English, Portuguese, French, Italian, German and Russian. |

<table>
<tr><td width="33%"><img src="assets/detalles/mapa.webp" alt="Map detail"></td><td width="33%"><img src="assets/detalles/vehiculo.webp" alt="Car detail"></td><td width="33%"><img src="assets/detalles/graficas.webp" alt="Live graph detail"></td></tr>
</table>

## Install

1. Download the **[32-bit APK](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.13/DashCore-1.12.13-arm32.apk)**, the one most Chinese head units use. If Android says it is not compatible, try the [64-bit APK](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.13/DashCore-1.12.13-arm64.apk).
2. Open it on the head unit and allow installing from that source.
3. Follow the setup: language, car, and GPS or OBD2.
4. Set Dashcore Car as the home screen.

### Add your phone

1. Install **[DashCore Link](https://github.com/FRITO-SALAMI/DashCore/releases/download/v1.12.13/DashCore-Link-1.3.0.apk)** on your Android 7+ phone.
2. Put both on the same Wi-Fi; your phone's hotspot works. Open **My car** on the phone.
3. On the radio, open **Vehicle care → Edit from the phone → Connect** and accept the matching code. It is only done once.
4. In **Parked**, turn on **Save with the app closed**. When you come back, tap **Take me to my car** and follow the arrow.

Tap any **?** in the app for tips.

### If Android warns you

Apps downloaded outside Google Play often get a Play Protect warning. Dashcore Car can also ask for **notification access**, which it uses to show and control music from other apps, and [Google blocks that combination in some countries](https://developers.google.com/android/play-protect/warning-dev-guidance?hl=es-419). It only looks at media player notifications and does not store or send the rest.

It asks for location (map, speed, weather), Bluetooth (OBD2, tire sensors, air suspension), music and files (USB drive, photos) and notifications (reminders). It does **not** ask for SMS, calls, contacts, camera, microphone, accessibility or root.

If Play Protect offers to scan the app, accept. If it blocks the install, keep Play Protect on and [send us a photo of the warning](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose).

Requires **Android 6.0 or newer**. To update, install the new version over the old one. Only download Dashcore Car from this repository or from [dashapk.vercel.app](https://dashapk.vercel.app/).

[Report a problem, suggest an idea or tell us if your radio works](https://github.com/FRITO-SALAMI/DashCore/issues/new/choose). Like it? Leave a ⭐.

---

Maps © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). Weather by [Open-Meteo](https://open-meteo.com/). [Third-party notices](THIRD_PARTY_NOTICES.md) · [License](LICENSE)

