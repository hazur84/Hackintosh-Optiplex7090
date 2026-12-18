# Dell OptiPlex 7090 Micro — OpenCore EFI (macOS Ventura)

[![Stars](https://img.shields.io/github/stars/hazur84/Hackintosh-Optiplex7090?style=flat&logo=github)](https://github.com/hazur84/Hackintosh-Optiplex7090/stargazers) [![Descargas](https://img.shields.io/github/downloads/hazur84/Hackintosh-Optiplex7090/total?style=flat&logo=github&label=descargas)](https://github.com/hazur84/Hackintosh-Optiplex7090/releases) [![OpenCore](https://img.shields.io/badge/OpenCore-1.0.8-blue?style=flat)](https://github.com/acidanthera/OpenCorePkg) [![macOS](https://img.shields.io/badge/macOS-Ventura%2013.7.8-black?style=flat&logo=apple)](https://support.apple.com/macos)

EFI de OpenCore para Dell OptiPlex 7090 Micro (Comet Lake, Core i3-10305) con macOS Ventura 13.7.8.

<img src="docs/fotos/optiplex-7090-micro-puertos.png" alt="Dell OptiPlex 7090 Micro, panel frontal y trasero con los puertos numerados del 1 al 15" width="58%"> <img src="docs/fotos/acerca-de-esta-mac.png" alt="Acerca de esta Mac en el OptiPlex 7090 Micro: Mac mini 2018, Intel Core i3 a 3.8 GHz, Intel UHD Graphics 630 de 1536 MB, 16 GB de RAM, macOS Ventura 13.7.8" width="29%">

<sub>Diagrama de puertos: © Dell Inc. Los dos DisplayPort traseros (14) son donde va el adaptador DP → HDMI pasivo.</sub>

> [!WARNING]
> **4K solo con un adaptador DisplayPort a HDMI pasivo.** En macOS, el DisplayPort nativo de este equipo **no genera señal 4K** (no da imagen). Conecta un cable o adaptador **pasivo** DP → HDMI en uno de los DisplayPort traseros y llévalo a una entrada HDMI del monitor. Así obtienes **4K a 30 Hz** o **1440p a 60 Hz**. 4K a 60 Hz no es posible en macOS con este equipo, y los adaptadores activos DP → HDMI 2.0 tampoco funcionan.
>
> **La causa es el chipset que trae el equipo: Intel Q570 (serie 500).** El driver de gráficos de macOS no soporta un procesador Comet Lake (10.ª generación) con un chipset serie 500, porque ninguna Mac usó esa combinación. No es un problema de configuración y no se arregla con parches de OpenCore. Detalles en [Video](#video).

> [!IMPORTANT]
> **Antes de usarla genera tu propio SMBIOS.** Los campos `MLB`, `ROM`, `SystemSerialNumber` y `SystemUUID` están vacíos a propósito en los tres config (ver [SMBIOS](#smbios)).

## Hardware

| Componente | Modelo | Notas |
|---|---|---|
| Equipo | Dell OptiPlex 7090 Micro | Chipset Intel Q570 (serie 500): es la causa de que el DisplayPort nativo no funcione en macOS |
| CPU | Intel Core i3-10305 (Comet Lake) | Gestión de energía nativa (SSDT-PLUG) |
| iGPU | Intel UHD Graphics 630 (`8086:9BC8`) | Metal 3, `device-id` falso `0x3E9B`. Salida solo por adaptador DP → HDMI pasivo |
| RAM | 16 GB | |
| Audio | Realtek ALC256 | AppleALC, `layout-id` 67 |
| Ethernet | Intel I219-LM (`8086:15F9`) | IntelMausi |
| Wi-Fi / BT | Intel Wi-Fi 6E AX210 (`8086:2725`), M.2 2230 | AirportItlwm (build de Ventura) + IntelBluetoothFirmware |
| NVMe | WD Green SN350 2 TB | NVMeFix, TRIM activo |
| USB | Controlador xHCI serie 500 (`8086:43ED`) | Mapeado con USBMap-7090.kext (15 puertos) |

Mapa USB y lista PCI en [`docs/`](docs).

## Qué funciona

| | Estado |
|---|---|
| Aceleración gráfica | ✅ Metal 3, 1536 MB de VRAM |
| Salida de video | ⚠️ Solo con adaptador DP → HDMI pasivo: 4K a 30 Hz o 1440p a 60 Hz |
| DisplayPort nativo | ❌ No da imagen (ver [Video](#video)) |
| 4K a 60 Hz | ❌ No es posible en macOS con este equipo |
| Ethernet | ✅ IntelMausi, `en0` integrada y principal |
| NVMe | ✅ TRIM activo |
| Wi-Fi | ✅ Menú de Wi-Fi nativo (AirportItlwm): 802.11ac en 2.4 y 5 GHz y Servicios de ubicación. Sin Wi-Fi 6/6E |
| Bluetooth | ✅ IntelBluetoothFirmware, IntelBTPatcher, BlueToolFixup |
| USB | ✅ Mapa propio de 15 puertos, `XhciPortLimit` desactivado |
| Reposo | ✅ Desde el menú; despierta con teclado, ratón o botón de encendido. Wi-Fi, Bluetooth, Ethernet, audio y USB regresan |
| Audio | ✅ Aparecen la salida y la entrada integradas (`layout-id` 67). Falta probarlo de oído |
| iMessage, FaceTime, iCloud | Sin probar |
| Wake-on-LAN | Ethernet: lo soporta IntelMausi y macOS lo arma, sin probar. Wi-Fi: no |

## Qué no funciona

- **DisplayPort nativo:** no hay imagen en macOS por el chipset Intel Q570 (serie 500) del equipo (ver [Video](#video)).
- **4K a 60 Hz:** por el mismo chipset, la única salida que funciona es HDMI 1.4 a través del adaptador pasivo, con un tope de 300 MHz.
- **Audio por HDMI:** la salida va en modo DVI.
- **Wi-Fi 6/6E:** AirportItlwm llega a 802.11ac. AirDrop y Continuity están limitados.
- **USB-A frontal y uno de los traseros:** solo enlazaron a USB 2.0 en las pruebas (ver [USB](#usb)).

## Video

**Conexión.** Un cable o adaptador **pasivo** DisplayPort → HDMI, desde uno de los dos DisplayPort traseros (número 14 en el diagrama de puertos) hasta una entrada HDMI del monitor. Si no hay imagen, prueba el otro DisplayPort: la config fuerza la salida en el puerto DDI C (conector 1 del framebuffer).

**Por qué no funciona el DisplayPort nativo: el chipset.** El OptiPlex 7090 trae un chipset Intel Q570 (serie 500), y con un procesador Comet Lake el driver de Coffee Lake de macOS lee la línea de detección (hot-plug) en bajo y todas las transferencias AUX de DisplayPort fallan (la lectura DPCD devuelve `0xe00002e2`), así que el enlace nunca se establece. Ninguna combinación de parches de conectores lo arregló. Los adaptadores activos DP → HDMI 2.0 necesitan esa misma negociación, por eso tampoco sirven. Apple nunca usó un procesador Comet Lake con chipset serie 500, y hasta Linux necesitó soporte específico para esta pareja (kernel 5.13).

**Lo que hace la config.**

| Propiedad (iGPU, `PciRoot(0x0)/Pci(0x2,0x0)`) | Valor | Para qué |
|---|---|---|
| `AAPL,ig-platform-id` | `07009B3E` | Framebuffer de Coffee Lake de escritorio |
| `device-id` | `9B3E0000` | Hace pasar la UHD 630 por una que macOS conoce |
| `framebuffer-patch-enable` | `01000000` | Activa los parches de conectores |
| `framebuffer-con1-type` | `00080000` | Conector 1 como HDMI: sube el límite de reloj de píxel de 162 a 300 MHz |
| `framebuffer-con1-flags` | `CF030000` | |
| `framebuffer-con1-busid` / `-index` / `-pipe` | `04000000` / `02000000` / `12000000` | |
| `AAPL01,override-no-connect` | EDID de 256 bytes | La descripción del monitor que usa macOS, porque no puede leer la real |
| `enable-hdmi-dividers-fix` | `01000000` | |

Argumento de arranque: `igfxonln=1` (fuerza la salida como conectada).

>[!NOTE]
>- **No parchees `framebuffer-stolenmem` ni `framebuffer-fbmem`.** Con los parches típicos de 19 MB / 9 MB el driver rechaza el 4K (`Driver_Validation ... 0xe00002e6`) y solo ofrece 1440p. Los valores de fábrica funcionan con esta BIOS.
>- **El límite es HDMI 1.4:** 300 MHz de reloj de píxel, es decir 3840 × 2160 a 30 Hz o 2560 × 1440 a 60 Hz.
>- **macOS no detecta el monitor.** El EDID inyectado es fijo: un monitor que no acepte el modo inyectado se queda en negro. Por eso hay dos config.

### Los dos config

Están en `EFI/OC/` y solo cambian en el EDID inyectado. Todo lo demás es igual.

| Archivo | Modo por defecto | Otros modos | Product ID del EDID |
|---|---|---|---|
| `config-4k30.plist` | 3840 × 2160 a 30 Hz, con modos HiDPI escalados | 2560 × 1440 a 60 Hz, 1920 × 1080 a 60 Hz | `0x7091` |
| `config-1440p60.plist` | 2560 × 1440 a 60 Hz | 1920 × 1080 a 60 Hz. Sin modos 4K | `0x7093` |

OpenCore solo carga `config.plist`, que viene como copia de `config-4k30.plist`. Para usar el otro, cópialo encima de `config.plist`.

>[!TIP]
>Con un monitor 4K usa `config-4k30.plist` y la resolución "se ve como 2560 × 1440": macOS manda la señal 4K y escala él mismo, y el texto se ve nítido. Con `config-1440p60.plist` en un monitor 4K, el monitor estira la imagen de 1440p y se ve borrosa.
>
>Tener un disco con el config de 4K y una USB con el de 1440p (eligiéndola con **F12** al encender) permite cambiar de monitor sin quedarse sin imagen.

**¿Necesitas 4K a 60 Hz?** En macOS, la única opción con este equipo es un adaptador USB con DisplayLink (chip DL-6950 o más nuevo). En Linux, el DisplayPort nativo sí da 4K a 60 Hz con un cable DP a DP.

## Software

| | Versión |
|---|---|
| OpenCore | 1.0.8 (RELEASE) |
| macOS | Ventura 13.7.8 |
| SMBIOS | Macmini8,1 |

### Kexts

| Kext | Versión |
|---|---|
| Lilu | 1.7.2 |
| VirtualSMC + SMCProcessor + SMCSuperIO | 1.3.8 |
| WhateverGreen | 1.7.1 |
| AppleALC | 1.9.8 |
| IntelMausi | 1.0.8 |
| NVMeFix | 1.1.3 |
| USBMap-7090 | 2.0 (mapa propio del 7090 Micro, 15 puertos) |
| AirportItlwm | 2.3.0, **build de Ventura** (`MinKernel` 22.0.0, `MaxKernel` 22.99.99) |
| BlueToolFixup | 2.7.2 (BrcmPatchRAM) |
| IntelBluetoothFirmware + IntelBTPatcher | 2.4.0 |

### ACPI

`SSDT-PLUG-DRTNIA`, `SSDT-EC-USBX-DESKTOP`, `SSDT-AWAC`, `SSDT-RHUB-PC00-XHCI`

### Drivers UEFI

`OpenRuntime`, `HfsPlus`, `OpenCanopy`, `AudioDxe`, `ResetNvramEntry`

## Arranque

- Selector gráfico (OpenCanopy, tema GoldenGate), timeout de 5 s.
- Recovery y Reset NVRAM están ocultos (`HideAuxiliary`); pulsa **Espacio** en el selector para verlos.
- Sonido de arranque activado (`PlayChime = Enabled`).
- `boot-args`: `keepsyms=1 igfxonln=1`, sin modo detallado.
- SIP activado y `SecureBootModel = Default` (AirportItlwm no carga con `Disabled`).
- Quirks relevantes: `AppleXcpmCfgLock`, `DisableIoMapper`, `DevirtualiseMmio`, `ProtectUefiServices`, `RebuildAppleMemoryMap`, `SyncRuntimePermissions`; `XhciPortLimit` y `SetupVirtualMap` desactivados.

## SMBIOS

1. Descarga [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) (o usa `macserial -m Macmini8,1 -n 1`, en `Utilities/macserial` del [release de OpenCore](https://github.com/acidanthera/OpenCorePkg/releases)) y genera un SMBIOS para **Macmini8,1**.
2. En `config.plist → PlatformInfo → Generic`, rellena:
   - `SystemSerialNumber` → Serial
   - `MLB` → Board Serial
   - `SystemUUID` → SmUUID (o `uuidgen` en Terminal)
   - `ROM` → la MAC del Ethernet sin `:` (6 bytes): `ifconfig en0 | awk '/ether/{print $2}'`
3. Haz lo mismo en `config-4k30.plist` y `config-1440p60.plist`, para que no se pierda al cambiar de config.
4. Comprueba en [checkcoverage.apple.com](https://checkcoverage.apple.com) que el serial **no** sea válido.
5. Valida el resultado con `Utilities/ocvalidate config.plist` del mismo release de OpenCore.

## Instalación

1. Crea la USB de instalación de macOS Ventura con la [guía de Dortania](https://dortania.github.io/OpenCore-Install-Guide/installer-guide/mac-install.html).
2. Descarga `EFI-OptiPlex7090Micro-OC1.0.8.zip` del [release v1.0](https://github.com/hazur84/Hackintosh-Optiplex7090/releases/tag/v1.0).
3. Monta la partición EFI de la USB con [OCAuxiliaryTools](https://github.com/ic005k/OCAuxiliaryTools) y copia ahí la carpeta `EFI`.
4. Elige el config de tu monitor (ver [Los dos config](#los-dos-config)) y rellena el [SMBIOS](#smbios).
5. Configura la BIOS (ver abajo), conecta el monitor con el adaptador DP → HDMI pasivo y arranca desde la USB con **F12**.
6. Después de instalar, copia la carpeta `EFI` a la partición EFI del disco y aplica los ajustes de [Reposo y energía](#reposo-y-energía).

## Ajustes de BIOS recomendados (Dell)

Pulsa **F2** al encender. Los nombres pueden variar según la versión de la BIOS.

| Opción | Valor |
|---|---|
| Boot Sequence → Boot List Option | UEFI |
| Secure Boot | Desactivado |
| SATA/NVMe Operation | AHCI/NVMe (no RAID On) |
| Virtualization (VT-d) | Puede quedar activado (`DisableIoMapper` está activo) |
| Wake on LAN/WLAN | LAN Only (o LAN or WLAN) |
| Deep Sleep Control | Desactivado; si no, la tarjeta de red se queda sin energía y no puede despertar el equipo |
| USB Wake Support | Activado, para despertar con teclado o ratón |

El OptiPlex 7090 tiene **CFG Lock** activo y no se puede quitar desde la BIOS, por eso está activado `AppleXcpmCfgLock`.

## Reposo y energía

Ajustes de macOS usados con esta EFI (una sola vez):

```bash
sudo pmset -a hibernatemode 0 standby 0 powernap 0 proximitywake 0
```

`hibernatemode 3` y `standby` escriben la RAM en el disco y suelen fallar al despertar en un Hackintosh. Power Nap y proximity wake causan despertares que no pediste. `womp` (activar con acceso a la red) queda encendido para Wake-on-LAN.

macOS sigue programando un despertar de mantenimiento cada dos horas para Bonjour y la red. Es el comportamiento normal de una Mac.

## Wi-Fi y Bluetooth (Intel AX210)

Dos ajustes que necesitan estos kexts:

- **`Misc → Security → SecureBootModel` = `Default`.** AirportItlwm no carga con `Disabled`.
- **NVRAM** (`7C436110-AB2A-4BBB-A880-FE41995C9F82`, en `Add` y en `Delete`): `bluetoothExternalDongleFailed` = `00` y `bluetoothInternalControllerInfo` = `0000000000000000000000000000`. Sin ellos el controlador muestra `Address: NULL` y el Bluetooth queda apagado.

>[!TIP]
>**Sin una AX210:** desactiva los cuatro kexts de Wi-Fi y Bluetooth. Una Broadcom BCM4360 en la misma ranura M.2 (por ejemplo BCM94360NG, M.2 2230 llave A+E) funciona de forma nativa en Ventura, sin kexts y con Continuity completo, pero en Sonoma y posteriores necesita los parches de raíz de OCLP. Si usas otra tarjeta Intel, revisa la [lista de compatibilidad de itlwm](https://openintelwireless.github.io/itlwm/Compat.html).

## USB

`USBMap-7090.kext` mapea 15 puertos del controlador xHCI serie 500 (`8086:43ED`), así que `XhciPortLimit` está desactivado. Solo se usa `SSDT-RHUB-PC00-XHCI`: el controlador está en `_SB.PC00.XHCI`.

| Conector | Puerto USB 2 | Puerto USB 3 | Resultado en macOS |
|---|---|---|---|
| USB-C frontal | `HS02` | `SS03` (19) | USB 3 |
| USB-A trasero (tres de los cuatro) | `HS05`, `HS06`, `HS09` | `SS04`, `SS05`, `SS06` (20-22) | USB 3 |
| USB-A trasero (el cuarto) | `HS10` | probablemente 23 o 24 | Solo USB 2.0 en las pruebas |
| USB-A frontal | `HS01` | probablemente 23 o 24 | Solo USB 2.0 en las pruebas |
| Bluetooth interno (ranura M.2) | `HS14` | | Interno (255) |
| Reservados | | `SS01`, `SS02`, `SS07`, `SS08` (17, 18, 23, 24) | Se conservan para que un dispositivo USB 3 en los dos últimos conectores no desaparezca |

Dell indica que todos los puertos del Micro son USB 3.2. El frontal y uno trasero solo negociaron USB 2.0 con la memoria USB 3 usada para mapear, aun con los puertos 17 a 24 activos. Al quitar del mapa los puertos 23 y 24, esa memoria no aparecía en el frontal; por eso se quedan. El USB-C tiene tipo 9 (con switch) y solo se probó una orientación del cable.

## Scripts

En [`scripts/`](scripts) hay dos herramientas de post-instalación para macOS (bash, en español).

### `gatekeeper.sh`: «Cualquier sitio» en Privacidad y seguridad

    bash scripts/gatekeeper.sh            # dice cómo está y pregunta si lo desactiva
    bash scripts/gatekeeper.sh estado     # solo dice cómo está
    bash scripts/gatekeeper.sh activar    # vuelve a activar Gatekeeper

Pide tu contraseña. El instalador de apps no lo necesita.

### `instalar_apps.sh`: instala tus apps en un macOS Ventura limpio

    bash scripts/instalar_apps.sh lista   # solo dice qué ya está y qué falta
    bash scripts/instalar_apps.sh         # instala todo lo que falte

- Córrelo con tu usuario, **sin sudo**. Pide tu contraseña una vez.
- Homebrew tarda de 10 a 20 min la primera vez y MacTeX baja unos 7 GB. Deja unos 40 GB libres.
- Se puede volver a correr: salta lo instalado. Al final deja `Resultado-instalar-apps.txt` en tu Escritorio.
- Para quitar o agregar apps, edita las listas del principio del script (un `#` al inicio = no se instala).
- También está en [hazur84/instalar-apps-ventura](https://github.com/hazur84/instalar-apps-ventura).

## Compatibilidad con macOS Sonoma (14) y Sequoia (15)

Esta EFI está probada en **macOS Ventura (13)**. El SMBIOS **Macmini8,1** y la UHD 630 siguen teniendo soporte en Sonoma y Sequoia, así que puede servir de base.

Puntos a revisar:

- **Wi-Fi (AirportItlwm):** el kext incluido es el build de Ventura y no carga en otra versión. Descarga el build de AirportItlwm para tu versión de macOS, o usa `itlwm` con HeliPort.
- **Kexts y OpenCore:** actualiza Lilu, WhateverGreen, AppleALC, VirtualSMC y OpenCore a sus últimas versiones antes de actualizar macOS.
- **Respaldo:** haz una copia de la EFI que funciona y prueba la nueva desde una USB antes de cambiar la del disco.

> ⚠️ Esta configuración no se ha probado en Sonoma ni Sequoia en este equipo. Si la pruebas, abre un *issue* para comentar el resultado.

## Herramientas

1. [OpenCore](https://github.com/acidanthera/OpenCorePkg/releases) (el manual está en `Docs/Configuration.pdf`; `ocvalidate` y `macserial` en `Utilities`)
1. [ProperTree](https://github.com/corpnewt/ProperTree) para editar archivos `.plist`
1. [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) para generar el SMBIOS
1. [OCAuxiliaryTools](https://github.com/ic005k/OCAuxiliaryTools) para montar la partición EFI y editar el `config.plist`
1. [Hackintool](https://github.com/benbaker76/Hackintool) para revisar conectores del framebuffer y rutas PCI
1. [USBToolBox](https://github.com/USBToolBox/tool) para mapear puertos USB

## Historial de estrellas

[![Star History Chart](https://api.star-history.com/svg?repos=hazur84/Hackintosh-Optiplex7090&type=Date)](https://star-history.com/#hazur84/Hackintosh-Optiplex7090&Date)

Si esta EFI te sirvió, deja una ⭐ en el repositorio.

## Historial de cambios

| Fecha | macOS | OpenCore | Notas |
|---|---|---|---|
| 2026/12/17 | Ventura 13.7.8 | 1.0.8 | Release [v1.0](https://github.com/hazur84/Hackintosh-Optiplex7090/releases/tag/v1.0): EFI publicada con el SMBIOS vacío, entradas de ACPI sin usar quitadas, advertencia de video 4K. |
| 2026/11/16 | Ventura 13.7.8 | 1.0.8 | Wi-Fi y Bluetooth Intel AX210 (AirportItlwm, IntelBluetoothFirmware, IntelBTPatcher, BlueToolFixup); `SecureBootModel` Default. Mapa USB real de 15 puertos, `XhciPortLimit` desactivado, un solo `SSDT-RHUB`. Reposo probado y ajustes de `pmset`. |
| 2026/11/16 | Ventura 13.7.8 | 1.0.8 | Primera versión: aceleración gráfica completa y video por cable DP → HDMI, con config de 4K 30 Hz y 1440p 60 Hz. |

## Pendientes

1. Probar el audio de oído y Wake-on-LAN por Ethernet.
2. Encontrar los puertos USB 3 del USB-A frontal y del cuarto trasero.
3. Probar iMessage, FaceTime e iCloud.
4. Probar Sonoma y Sequoia.

## Créditos

- [Acidanthera](https://github.com/acidanthera): OpenCore, Lilu, VirtualSMC, WhateverGreen, AppleALC, IntelMausi, NVMeFix, BrcmPatchRAM
- [OpenIntelWireless](https://github.com/OpenIntelWireless): AirportItlwm, IntelBluetoothFirmware
- [Dortania](https://dortania.github.io/OpenCore-Install-Guide/): guía de instalación
- [CorpNewt](https://github.com/corpnewt): GenSMBIOS, ProperTree
