# Первая установка: стоковый SM-G780G (r8q) через LineageOS Recovery

Полная инструкция для **Samsung Galaxy S20 FE 4G SM-G780G (r8q, SM8250)**,
который ещё работает на стоковом Android: разблокировка загрузчика, временный
bootstrap через **LineageOS Recovery** с root-ADB, установка Arch Linux ARM на
`userdata` (`/dev/sda36`), прошивка загрузочного образа Arch в `recovery`
(`/dev/sda24`) и загрузка напрямую стоковым Samsung ABL.

Проверенная стоковая прошивка: `G780GXXU3CVC2` / `G780GOXM3CVC1` (Android 12,
One UI 4.1). Проверенное ядро: `7.3.0-rc6-omamobile-push1`. Английская версия:
[`INSTALL.md`](INSTALL.md).

```text
stock ABL -> /dev/sda24 (раздел recovery, загрузочный образ Arch)
          -> ядро + ramdisk -> монтирование /dev/sda36 (userdata, ext4) -> systemd
```

В `/dev/sda13` (`misc`) записана Android BCB-команда `boot-recovery`, поэтому
стоковый ABL всегда загружает `recovery` (`sda24`), а не `boot` (`sda23`).
LineageOS Recovery — только временный инструмент для получения root-шелла по
ADB; перед первым запуском Arch он заменяется нашим образом.

## 1. Требования, риски и предупреждения

Прочитайте до любых действий с телефоном:

- **Потеря данных:** форматирование `userdata` (`/dev/sda36`) стирает Android,
  все приложения, фото и внутреннюю память. Разблокировка загрузчика тоже
  стирает телефон. Сделайте резервные копии заранее.
- **Только SM-G780G / r8q:** это **Galaxy S20 FE 4G** (LTE, Snapdragon 865,
  без 5G-модема). Не прошивайте эти файлы в SM-G780F (Exynos), 5G-модели
  Galaxy S20 FE (SM-G781B / SM-G781U и др.) или другие модели.
- **Никогда не пишите эти образы в `boot` (`/dev/sda23`, 64 МиБ).** Образ Arch
  занимает 82 694 144 байт и предназначен только для `recovery` (`/dev/sda24`).
  Прошивка в `boot` ломает загрузку и отправляет телефон в Download Mode.
- **Загрузчик должен быть разблокирован** (`ro.boot.flash.locked=0`,
  `ro.boot.vbmeta.device_state=unlocked`). Разблокировка навсегда включает Knox;
  Samsung Pay/Pass/Secure Folder перестанут работать.
- **Путь отката:** держите на ПК стоковую прошивку SM-G780G (AP/BL/CP/CSC).
  Это единственный способ гарантированно вернуться на Android.
- **Риск и гарантия:** кастомные загрузочные образы и изменённый `vbmeta`
  обнаруживаются Samsung; все действия выполняются на ваш риск.
- **Не коммитьте в публичный репозиторий** приватные AVB-ключи, проприетарные
  `.mbn`, бэкапы, личные данные, Wi-Fi/VPN-конфиги.
- **Хост:** Linux-ПК с `adb`, `python3`, `openssl`, `tar`, `gzip`, `zstd`,
  `sha256sum`, исправным USB-кабелем с передачей данных и `samloader` (или
  другим Samsung-флешером: Odin4/Heimdall). Заряд телефона не ниже 50%.

## 2. Файлы и контрольные суммы

Все команды на хосте ниже выполняются из корня репозитория.

```sh
git clone https://github.com/Milordick/r8q-arch-abl.git r8q-arch-abl
cd r8q-arch-abl
```

Артефакты опубликованы в [Релизах](https://github.com/Milordick/r8q-arch-abl/releases)
и лежат в `artifacts/`:

| Файл | Размер (байт) | SHA-256 |
| --- | ---: | --- |
| `artifacts/recovery-omamobile-binfmt-20261217.img` | 82694144 | `5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422` |
| `artifacts/recovery-omamobile-stable-all-final.img` (запасной) | 82694144 | `b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4` |
| `artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst` | 19256284 | `910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd` |

Внешние файлы, которые нужно скачать:

```sh
mkdir -p lineage_r8q

# Проверенный LineageOS 24.0 r8q recovery (nightly 2026-12-12)
curl -L -o lineage_r8q/recovery.img \
  https://mirrorbits.lineageos.org/full/r8q/20261212/recovery.img
curl -L -o lineage_r8q/vbmeta.img \
  https://mirrorbits.lineageos.org/full/r8q/20261212/vbmeta.img

# Базовый rootfs Arch Linux ARM aarch64
curl -L -o ArchLinuxARM-aarch64-latest.tar.gz \
  https://archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz
```

| Файл | Размер (байт) | SHA-256 (проверенные файлы) |
| --- | ---: | --- |
| `lineage_r8q/recovery.img` | 82694144 | `5a35be4a864eacfb9709d4f924076b726f18e4c8cb910cc4677bbfc59ac772dc` |
| `lineage_r8q/vbmeta.img` | 8192 | `663e4e744406359d4fe5fb39b60aee79c2d07874d56e5786ff3c2879cfff2706` |
| `ArchLinuxARM-aarch64-latest.tar.gz` | 829367415 | `42a4eeaa038994ffd31fa173256ef2f0ef511358eeb41b9ea1f8626391b9b319` |

`ArchLinuxARM-aarch64-latest.tar.gz` периодически пересобирается на стороне
Arch Linux ARM; хеш выше — проверенный тарболл (2026-12-14). Более новые
снимки с той же структурой тоже должны работать. Если проверенный nightly
LineageOS удалён с зеркала, возьмите другой сбой LineageOS 24.0 для `r8q`
(Android 16/17) и скачайте его `recovery.img` + `vbmeta.img`.

Проверьте контрольные суммы до прошивки:

```sh
sha256sum -c <<'EOF'
5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422  artifacts/recovery-omamobile-binfmt-20261217.img
b2627dbd9f6dbf5075621a9b33bd3d60e1fc81b246588fa6c9327c48d47fb0a4  artifacts/recovery-omamobile-stable-all-final.img
910623798508af8a365dfe85c140fda8fb555343f65731b9e96a1d3374052abd  artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst
5a35be4a864eacfb9709d4f924076b726f18e4c8cb910cc4677bbfc59ac772dc  lineage_r8q/recovery.img
663e4e744406359d4fe5fb39b60aee79c2d07874d56e5786ff3c2879cfff2706  lineage_r8q/vbmeta.img
42a4eeaa038994ffd31fa173256ef2f0ef511358eeb41b9ea1f8626391b9b319  ArchLinuxARM-aarch64-latest.tar.gz
EOF
scripts/verify-reference.sh
```

**Проприетарная прошивка (не входит в репозиторий):** скопируйте
`a650_zap.mbn`, `adsp.mbn`, `cdsp.mbn`, `slpi.mbn`, `venus.mbn` из собственной
стоковой прошивки/телефона в каталог `fw/` на хосте и добавьте туда шесть
файлов `.jsn` из overlay репозитория, чтобы проверить полный комплект. Пути,
SHA-256 и команда проверки описаны в [`firmware/README.md`](firmware/README.md)
и [`scripts/verify-firmware.sh`](scripts/verify-firmware.sh):

```sh
mkdir -p fw
# положите сюда 5 файлов .mbn из стока r8q
cp rootfs/usr/lib/firmware/qcom/sm8250/samsung/r8q/*.jsn fw/
scripts/verify-firmware.sh fw
ls -lh fw/
```

`verify-firmware.sh fw` должен вывести `firmware verification: OK (fw)`.

## 3. Подготовка телефона: разблокировка и бэкап стока

1. Загрузите стоковый Android, включите **Для разработчиков** -> **Разблокировка
   OEM** и убедитесь, что загрузчик уже разблокирован. С подключённого по ADB
   ПК проверьте:

   ```sh
   adb devices
   adb shell getprop ro.boot.flash.locked          # должно быть 0
   adb shell getprop ro.boot.vbmeta.device_state   # должно быть unlocked
   adb shell getprop ro.boot.verifiedbootstate     # orange на разблокированном стоке
   ```

   Если locked — разблокируйте стандартным способом Samsung (тумблер OEM
   Unlocking -> выключить -> зажать **Vol-Up + Vol-Down**, подключить USB,
   нажать **Vol-Up** для входа в режим разблокировки и подтвердить стирание).
   Разблокировка стирает все данные. С заблокированным загрузчиком дальше не
   идти.

2. Сделайте резервную копию личных данных из Android (MTP, `adb pull /sdcard`,
   облако).

3. Сохраните на ПК стоковую прошивку именно **SM-G780G**. Из её AP-тарболла
   заранее достаньте `boot.img.lz4`, `recovery.img.lz4`, `vbmeta.img.lz4` —
   это стоковый комплект для восстановления (точные имена немного зависят от
   версии прошивки). Никогда не используйте прошивку другой модели.

4. Перезагрузите телефон в **Download Mode**:

   ```sh
   adb reboot download
   ```

   Если Android не загружается или циклически перезагружается: зажмите
   **Vol-Down + Power** на 7–10 секунд, и как только экран погаснет, зажмите
   **Vol-Up + Vol-Down**, подключив USB-кабель; на экране предупреждения нажмите
   **Vol-Up**. Проверьте устройство в USB:

   ```sh
   lsusb | grep -E '04e8:685d|Samsung'
   ```

   `04e8:685d` — это Download Mode на Samsung SM8250. Если устройства нет,
   заново войдите в Download Mode с другим кабелем/портом.

## 4. Прошивка LineageOS Recovery (временный root-ADB bootstrap)

При подключённом Download Mode:

```sh
samloader flash --wait \
  -p RECOVERY lineage_r8q/recovery.img \
  -p VBMETA lineage_r8q/vbmeta.img
```

Проверенный вызов `samloader` (2.2.0) пишет только `RECOVERY` и `VBMETA`. Если
используете другой Samsung-флешер (Odin4/Heimdall), прошейте те же два файла в
те же два раздела; полный пакет прошивки здесь не нужен.

Если `samloader` сообщает об ошибке handshake/timeout: отключите кабель,
заново войдите в Download Mode, убедитесь, что `lsusb` показывает `04e8:685d`,
и повторите. Не запускайте несколько флешеров одновременно. Учтите, что
`samloader print-pit` и `dump-pit` перезагружают телефон без `--no-reboot`.

После успешной прошивки телефон перезагружается. **Сразу зажмите
`Vol-Up + Power`**, чтобы попасть в экран LineageOS Recovery. Если телефон
загрузил стоковый Android, он может вернуть стоковый recovery поверх `sda24`;
снова войдите в recovery комбинацией клавиш или прошейте LineageOS Recovery
ещё раз.

В LineageOS Recovery (Volume Up/Down — перемещение, Power — выбор):

1. Откройте `Advanced` -> `Enable ADB`.
2. На хосте проверьте root-доступ по ADB:

   ```sh
   adb devices
   # <serial>    recovery
   adb shell id
   # uid=0(root) gid=0(root) ...
   ```

Если `adb devices` показывает `unauthorized`, подтвердите запрос на экране
телефона или выполните `adb kill-server && adb devices` и включите ADB заново.

## 5. Бэкап разделов из ADB LineageOS Recovery

Вы уже прошили LineageOS recovery поверх стокового `recovery` и `vbmeta`.
Сохраните разделы, которые мы изменим или которые пригодятся для отката
(`misc`, стоковый `boot`):

```sh
mkdir -p backups/first-time
adb shell 'dd if=/dev/block/by-name/misc of=/tmp/misc-before.img bs=4M'
adb pull /tmp/misc-before.img backups/first-time/misc-before.img
adb shell 'dd if=/dev/block/by-name/boot of=/tmp/boot-stock.img bs=4M'
adb pull /tmp/boot-stock.img backups/first-time/boot-stock.img
adb shell 'sha256sum /tmp/misc-before.img /tmp/boot-stock.img /dev/block/by-name/misc /dev/block/by-name/boot'
adb shell 'rm -f /tmp/misc-before.img /tmp/boot-stock.img'
sha256sum backups/first-time/*.img
```

Храните `backups/first-time/` и стоковую прошивку AP/BL/CP/CSC на ПК. В
репозиторий они не входят.

## 6. Установка Arch Linux ARM на `userdata` (`/dev/sda36`)

Все команды этого раздела выполняются, пока телефон в LineageOS Recovery с
включённым root-ADB. **Все данные Android на `userdata` будут уничтожены.**

### 6.1 Форматирование `userdata` в ext4 с журналом

```sh
adb shell 'umount /data /mnt/rootfs 2>/dev/null || true'
adb shell 'mkfs.ext4 -F -L arch-r8q /dev/block/by-name/userdata'
adb shell 'tune2fs -l /dev/block/by-name/userdata | grep -E "Filesystem volume name|Filesystem features|Filesystem state"'
```

Ожидается: метка `arch-r8q`, в features есть `has_journal` (и `extent` и т.д.
от e2fsprogs 1.47.x), состояние `clean`. Затем смонтируйте раздел:

```sh
adb shell 'mkdir -p /mnt/rootfs && mount -t ext4 /dev/block/by-name/userdata /mnt/rootfs'
adb shell 'df -h /mnt/rootfs'
```

Если mount отклонён SELinux в вашей сборке recovery, выполните
`adb shell 'setenforce 0'` и повторите (recovery обычно и так permissive). В
крайнем случае смотрите аварийный telnet-шелл в §11.3.

### 6.2 Распаковка базового Arch Linux ARM

`/tmp` в recovery — это RAM-диск. Загрузите, распакуйте и сразу удалите архив,
чтобы не занимать память:

```sh
adb push ArchLinuxARM-aarch64-latest.tar.gz /tmp/arch.tar.gz
adb shell 'tar -xzf /tmp/arch.tar.gz -C /mnt/rootfs && rm -f /tmp/arch.tar.gz'
adb shell 'ls -l /mnt/rootfs/usr/lib/systemd/systemd /mnt/rootfs/etc/passwd /mnt/rootfs/home/alarm'
```

Если в вашем recovery toybox `tar -z` не поддерживается, используйте:
`adb shell 'gzip -dc /tmp/arch.tar.gz | tar -xf - -C /mnt/rootfs'`.

### 6.3 Распаковка overlay из репозитория

Соберите tar overlay на хосте с владельцем root. Скрипт bootstrap из §6.4 всё
равно исправит владельцев, но с GNU tar `--owner/--group` чище:

```sh
tar -C rootfs --owner=0 --group=0 --numeric-owner -cf /tmp/r8q-overlay.tar .
adb push /tmp/r8q-overlay.tar /tmp/r8q-overlay.tar
adb shell 'tar -xf /tmp/r8q-overlay.tar -C /mnt/rootfs && rm -f /tmp/r8q-overlay.tar'
```

Добавляются systemd-юниты r8q, конфиги Hyprland/Quickshell, профили
NetworkManager, правила udev/modprobe/sysctl, UCM2 audio, локальные скрипты,
`.jsn` service registry и `vpu_drv_video.so`.

### 6.4 Установка подходящих модулей ядра

В архиве модулей лежит `lib/modules/7.3.0-rc6-omamobile-push1/` (1820 `.ko`,
включая стоковый `msm.ko` 587 МГц, исправленные `qcom-iris.ko` и
`max77705_usbc.ko`, а также `modules.dep`). В LineageOS Recovery нет `zstd`,
поэтому сначала перепакуйте архив в gzip на хосте:

```sh
zstd -dc artifacts/modules-7.3.0-rc6-omamobile-push1-20261217.tar.zst \
  | gzip -1 > /tmp/r8q-modules.tar.gz
adb push /tmp/r8q-modules.tar.gz /tmp/r8q-modules.tar.gz
adb shell 'mkdir -p /mnt/rootfs/lib/modules && tar -xzf /tmp/r8q-modules.tar.gz -C /mnt/rootfs/lib/modules && rm -f /tmp/r8q-modules.tar.gz'
adb shell 'ls -d /mnt/rootfs/lib/modules/7.3.0-rc6-omamobile-push1 && ls -l /mnt/rootfs/lib/modules/7.3.0-rc6-omamobile-push1/modules.dep'
```

В Arch Linux ARM `/lib` — симлинк на `usr/lib`, поэтому файлы окажутся в
`/usr/lib/modules/7.3.0-rc6-omamobile-push1`. Загрузочный образ и модули —
это пара: без этих модулей экран остаётся на simpledrm/чёрном экране, а
msm/GPU/audio/Wi-Fi не заработают.

### 6.5 Проприетарная прошивка с вашего устройства

Скопируйте `.mbn` из своей стоковой прошивки в `fw/` на хосте вместе с `.jsn`
из overlay (полный список и хеши — в `firmware/README.md`), проверьте весь
каталог, затем:

```sh
scripts/verify-firmware.sh fw
adb shell 'mkdir -p /mnt/rootfs/lib/firmware/qcom/sm8250/samsung/r8q'
adb push fw/a650_zap.mbn fw/adsp.mbn fw/cdsp.mbn fw/slpi.mbn fw/venus.mbn \
  /mnt/rootfs/lib/firmware/qcom/sm8250/samsung/r8q/
adb shell 'ls -l /mnt/rootfs/lib/firmware/qcom/sm8250/samsung/r8q/'
```

Файлы `.jsn` уже есть в overlay; проприетарные `.mbn` никогда не хранятся в
git. Если в `fw/` лежат и ваши `.jsn` из стока, их можно дополнительно залить —
необязательно, файлы из overlay уже совпадают с эталонными хешами. Если
`verify-firmware.sh fw` ругается, проверьте, что все 11 файлов лежат
непосредственно в `fw/`, а не во вложенном каталоге.

### 6.6 Настройка пользователя, SSH и systemd-юнитов

Создайте SSH-ключ на хосте, если его ещё нет:

```sh
ls ~/.ssh/id_ed25519.pub || ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519
```

Загрузите скрипт и публичный ключ, затем запустите bootstrap на смонтированном
rootfs:

```sh
adb push scripts/bootstrap-rootfs.sh /tmp/bootstrap-rootfs.sh
adb push ~/.ssh/id_ed25519.pub /tmp/r8q-root.pub
adb shell 'ROOT=/mnt/rootfs sh /tmp/bootstrap-rootfs.sh --pubkey /tmp/r8q-root.pub --swap-gib 4'
```

Ожидаемая последняя строка: `rootfs bootstrap OK: root=/mnt/rootfs
user=coshick uid=1000 swap=4G`. Скрипт:

- переименовывает пользователя ALARM `alarm` в `coshick` (uid/gid 1000),
  переносит `/home/alarm` в `/home/coshick` и создаёт совместимый симлинк
  `/home/alarm -> coshick`;
- ставит ваш публичный ключ для `root` и `coshick` — вход root по ключу
  заработает сразу на первом запуске при стандартном Arch
  `PermitRootLogin prohibit-password`;
- записывает hostname `s20fe`, `/etc/fstab`, включает systemd-юниты r8q
  (USB NCM gadget, GPU/GPU boost, battery, wedge guard, Bluetooth agent,
  московскую синхронизацию времени, автологин getty, NetworkManager/Bluetooth
  после установки пакетов);
- создаёт `/swapfile` на 4 ГиБ (`--swap-gib 0` — без swap);
- исправляет владельцев: системные пути `root:root`, `/home/coshick`
  `1000:1000`.

При желании задайте хеш пароля root до первой загрузки: сгенерируйте на хосте
`openssl passwd -6` и передайте через `--root-hash '<хеш>'`. Иначе пароли
задаются после входа по SSH в §9.

Проверьте и аккуратно размонтируйте:

```sh
adb shell 'ls -l /mnt/rootfs/root/.ssh/authorized_keys /mnt/rootfs/home/coshick/.ssh/authorized_keys'
adb shell 'sync; umount /mnt/rootfs; sync'
adb shell 'grep /mnt/rootfs /proc/mounts || echo UNMOUNTED'
```

## 7. Прошивка загрузочного образа Arch в `recovery` (`/dev/sda24`) и BCB

Всё ещё в root-ADB LineageOS Recovery, при размонтированном `/mnt/rootfs`:

```sh
adb push artifacts/recovery-omamobile-binfmt-20261217.img /tmp/rec.img
adb shell 'dd if=/tmp/rec.img of=/dev/block/by-name/recovery bs=4M conv=fsync && sync'
adb shell 'sha256sum /tmp/rec.img /dev/block/by-name/recovery'
```

Оба значения SHA-256 должны быть
`5b2ad5b9feb7eb2ca3b3c6e37fa42204b3dc6d6814437af874267c12db546422`. Образ
занимает 82 694 144 байт и предназначен только для `recovery`. Никогда не
пишите его в `/dev/block/by-name/boot`.

Теперь запишите Android BCB-команду `boot-recovery` в первые 32 байта `misc`,
чтобы стоковый ABL загружал `recovery` (`sda24`) при каждом старте:

```sh
adb shell 'head -c 32 /dev/zero > /tmp/bcb.bin && \
  printf "boot-recovery" | dd of=/tmp/bcb.bin bs=1 conv=notrunc 2>/dev/null && \
  dd if=/tmp/bcb.bin of=/dev/block/by-name/misc bs=32 count=1 conv=notrunc && sync'
adb shell 'xxd -l 32 /dev/block/by-name/misc'
```

Первые байты должны быть `626f 6f74 2d72 6563 6f76 6572 7900 0000`
(`boot-recovery` + нулевое заполнение). На эталонном телефоне это даёт
`androidboot.boot_recovery=1` в `/proc/cmdline`. Удалите временные файлы и
перезагрузитесь из LineageOS Recovery:

```sh
adb shell 'rm -f /tmp/rec.img /tmp/bcb.bin /tmp/bootstrap-rootfs.sh /tmp/r8q-root.pub'
adb shell 'sync; reboot'
```

Теперь телефон загружается по цепочке стоковый ABL -> `sda24` (наш образ Arch)
-> auto-repair ramdisk -> `/dev/sda36` -> systemd.

## 8. Первая загрузка и первый вход по SSH

Первая загрузка занимает примерно 10–60 секунд. Экран может оставаться чёрным
или показывать текстовую консоль, пока systemd не загрузит модули GPU/дисплея —
это нормально. Телефон поднимает USB NCM gadget (`1d6b:0104`, IP
`172.16.42.1/24`).

На хосте найдите новый USB-сетевой интерфейс и назначьте ему адрес:

```sh
ip -br link
# Пример: enp9s0f3u3 — USB NCM интерфейс телефона
IFACE=enp9s0f3u3
sudo ip addr replace 172.16.42.2/24 dev "$IFACE"
sudo ip link set "$IFACE" up
ip -br addr show "$IFACE"
```

Вход по SSH с вашим ключом:

```sh
ssh -i ~/.ssh/id_ed25519 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  root@172.16.42.1
```

Первые проверки на телефоне:

```sh
uname -r                         # 7.3.0-rc6-omamobile-push1
cat /proc/cmdline                # есть androidboot.boot_recovery=1
cat /proc/sys/fs/binfmt_misc/status   # enabled
uptime -s
ip -br addr
```

Если `lsusb` показывает NCM gadget (`1d6b:0104`), но SSH не отвечает,
подождите ещё немного (первая загрузка systemd может ещё идти). Если SSH и
сети нет совсем, аварийный путь initramfs поднимает telnet root-шелл на
`172.16.42.1:23` — см. §11.3.

## 9. Завершение установки Arch по SSH

### 9.1 Интернет для телефона через USB

Телефон использует маршрут по умолчанию через `172.16.42.2` и DNS `1.1.1.1`.
Включите NAT на хосте (замените `$UPLINK` на интерфейс с интернетом из
`ip route show default`):

```sh
UPLINK=eno1    # или wlan0 и т.п.
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -o "$UPLINK" -j MASQUERADE
sudo iptables -A FORWARD -i "$IFACE" -o "$UPLINK" -j ACCEPT
sudo iptables -A FORWARD -i "$UPLINK" -o "$IFACE" -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
```

Если на хосте firewalld/ufw/nftables, добавьте эквивалентное правило
masquerade/forward для USB-интерфейса. Проверьте с телефона:

```sh
ping -c 2 1.1.1.1
curl -sI https://archlinuxarm.org | head -n 1
```

### 9.2 Часы, связка ключей, обновление и базовые пакеты

После чистого форматирования RTC сброшен. Установите время до операций с
ключами pacman:

```sh
date -u
timedatectl set-ntp true
timedatectl status
```

Если NTP недоступен, выполните `date -u +%s` на хосте и на телефоне
`date -u -s @<epoch-с-хоста>`. Затем:

```sh
pacman-key --init
pacman-key --populate archlinuxarm
pacman -Syu --noconfirm
```

Скопируйте список пакетов с хоста на телефон:

```sh
# на хосте, из корня репозитория:
scp -i ~/.ssh/id_ed25519 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  rootfs/packages-explicit.txt root@172.16.42.1:/root/packages-explicit.txt
```

```sh
# на телефоне:
pacman -S --needed --noconfirm - < /root/packages-explicit.txt
```

Если секция `[aur]` в `/etc/pacman.conf` ругается (в ALARM нет AUR-репозитория),
закомментируйте `[aur]` и его строку `Include` в `/etc/pacman.conf`. Если
зеркало устарело, замените `/etc/pacman.d/mirrorlist` на
`Server = http://mirror.archlinuxarm.org/$arch/$repo` (или актуальное зеркало).

### 9.3 Пользователи, локаль, модули и перезагрузка

```sh
locale-gen
passwd root
passwd coshick
for g in wheel audio input render video seat; do
  getent group "$g" >/dev/null || groupadd -r "$g"
done
usermod -aG wheel,audio,input,render,video,seat coshick
depmod -a 7.3.0-rc6-omamobile-push1
ls /lib/modules/7.3.0-rc6-omamobile-push1/msm.ko
ls /lib/firmware/qcom/sm8250/samsung/r8q/
sync
systemctl reboot
```

После перезагрузки SSH должен вернуться на тот же `172.16.42.1`. Входите как
`coshick` (ключ уже лежит в `/home/coshick/.ssh/authorized_keys`) или `root` и
переходите к §10.

## 10. Контрольный список проверки

Выполните на телефоне после финальной перезагрузки:

```sh
uname -r                                      # 7.3.0-rc6-omamobile-push1
zcat /proc/config.gz | grep CONFIG_BINFMT_MISC=y
cat /proc/sys/fs/binfmt_misc/status           # enabled
cat /proc/cmdline                             # есть androidboot.boot_recovery=1
sha256sum /dev/disk/by-partlabel/recovery     # 5b2ad5b9...4622
systemctl --failed
systemctl is-active NetworkManager bluetooth r8q-usb-gadget r8q-gpu 2>/dev/null
lsmod | grep -E 'msm|qcom_iris|max77705_usbc|ath11k|btqca|hci'
tune2fs -l /dev/disk/by-partlabel/userdata | grep -E 'Filesystem volume name|Filesystem features|Filesystem state'
dmesg | grep -Ei 'EXT4-fs error|gpu fault|smmu' | tail -n 20
```

Ожидается: `Filesystem volume name: arch-r8q`, `has_journal` в features,
состояние clean, ноль `EXT4-fs error`, нет ошибок GPU/SMMU, `systemctl --failed`
пуст (или только сервисы неустановленных пакетов). Детали по железу и
десктопу — в [`README.ru.md`](README.ru.md) §5 и [`README.md`](README.md).

## 11. Обновления, восстановление и откат

### 11.1 Обновление загрузочного образа и модулей из работающего Arch

Никогда не смешивайте загрузочный образ с модулями от другого релиза ядра.
Сначала установите подходящие модули, выполните `depmod`, затем прошейте
`sda24`:

```sh
# на хосте, если файлов ещё нет на телефоне:
scp artifacts/modules-<release>.tar.zst root@172.16.42.1:/root/
scp artifacts/recovery-<...>.img root@172.16.42.1:/root/
scp scripts/flash-recovery.sh root@172.16.42.1:/root/

# на телефоне:
tar --zstd -xpf /root/modules-<release>.tar.zst -C /lib/modules/
depmod -a <release>
ls /lib/modules/<release>/modules.dep
bash /root/flash-recovery.sh /root/recovery-<...>.img /dev/sda24 --yes
systemctl reboot
```

`scripts/flash-recovery.sh` отклоняет образы с неправильным заголовком/размером,
делает бэкап текущего `/dev/sda24` в `/root/sda24-backup-<timestamp>.img`,
пишет с `conv=fsync` и сверяет SHA-256 после чтения. Держите проверенный образ
и подходящие модули и на ПК, и на телефоне.

Из Download Mode (если Arch не загружается) прошивайте только `recovery`:
`samloader flash --wait -p RECOVERY <image>`; подходящие модули должны уже
лежать на `userdata` до загрузки.

### 11.2 Авторемонт ext4 и аварийный путь

Текущий загрузочный образ (`recovery-omamobile-binfmt-20261217.img`) содержит
auto-repair ramdisk. При каждой загрузке он проверяет состояние суперблока
ext4 и флаг recover; если ФС «грязная», запускает `e2fsck -p` и при
необходимости `e2fsck -f -y`, пишет лог в `/tmp/auto-fsck.log` (и, если есть
FAT ESP, в `/logs/auto-fsck.txt`), затем монтирует `/dev/sda36` и делает
`switch_root` в systemd. Не делайте жёсткие перезагрузки во время записи или
fsck.

Если `e2fsck` не справился, `userdata` не монтируется или в rootfs нет
systemd, initramfs переходит в аварийный режим: продолжает печатать heartbeat
на консоль и поднимает NCM gadget + **root telnet-шелл на `172.16.42.1:23`**
(без пароля; только по USB). Доступ и восстановление — в §11.3. Отслеживаемый
rescue ramdisk (`boot/ramdisk-rescue.cpio.gz`, `boot/rescue_init`) и заметки по
его сборке описаны в [`boot/README.md`](boot/README.md) для тяжёлых случаев
повреждения.

### 11.3 Аварийный telnet-шелл (доступ при сбое загрузки)

Когда initramfs не может смонтировать/загрузить rootfs, он создаёт тот же NCM
gadget с IP `172.16.42.1/24` и запускает `telnetd` на порту 23. На хосте:

```sh
IFACE=enp9s0f3u3
sudo ip addr replace 172.16.42.2/24 dev "$IFACE"
sudo ip link set "$IFACE" up
telnet 172.16.42.1 23
# или: nc 172.16.42.1 23
```

Полезные команды в этом BusyBox root-шелле:

```sh
cat /proc/uptime
cat /tmp/auto-fsck.log
umount /newroot 2>/dev/null
/usr/bin/e2fsck -f -y /dev/sda36
mount -t ext4 /dev/sda36 /newroot
ls /newroot/usr/lib/systemd/systemd
sync; reboot
```

Если `/dev/sda36` не чинится или потерян доступ по SSH/ключу, можно вернуться
во **LineageOS Recovery без потери userdata**:

1. Войдите в Download Mode (`Vol-Down + Power` 7–10 с, затем
   `Vol-Up + Vol-Down` при подключении USB; `lsusb` должен показать
   `04e8:685d`).
2. Снова прошейте Lineage recovery + vbmeta:
   `samloader flash --wait -p RECOVERY lineage_r8q/recovery.img -p VBMETA lineage_r8q/vbmeta.img`.
3. Загрузите LineageOS Recovery и включите `Advanced` -> `Enable ADB`.
4. Чините или правьте `userdata` в размонтированном виде:
   `adb shell 'umount /data /mnt/rootfs 2>/dev/null; e2fsck -f -y /dev/block/by-name/userdata'`
   (или смонтируйте в `/mnt/rootfs` и поправьте файлы, ключи, модули вручную).
5. Если плох только загрузочный образ, залейте проверенный образ обратно в
   `recovery` (`dd if=/tmp/rec.img of=/dev/block/by-name/recovery bs=4M conv=fsync`),
   сверьте SHA-256, убедитесь, что в `misc` осталась `boot-recovery`, и
   перезагрузитесь.

### 11.4 Критический Download Mode / неправильное ядро -> полный возврат на сток

Если залито неправильное/несовместимое ядро, загрузочный образ или `vbmeta`
(либо 82 694 144-байтный образ записан не в тот раздел), телефон может
остановиться в **Download Mode** с красным текстом ошибки (`SECURE CHECK FAIL`,
`KERNEL`, `recovery` и т.п.) или перезагружаться в Download Mode вместо Linux.
Это **не кирпич**: Download Mode — режим прошивки загрузчика, и он остаётся
рабочим, пока загрузчик цел и разблокирован. Не паникуйте, не прошивайте
случайные образы и никогда не пишите 82-МБ образ в `boot` (`sda23`).

**Шаг 1 — чистый вход в Download Mode и проверка USB.**

- Отключите USB. Зажмите **Vol-Down + Power** на 7–10 секунд до погасания
  экрана. Сразу зажмите **Vol-Up + Vol-Down**, подключите USB-кабель и нажмите
  **Vol-Up** на экране предупреждения.
- `lsusb | grep 04e8:685d` должен показать `04e8:685d`. Если устройства нет,
  повторите с другим USB-кабелем/портом (без хаба) и дайте телефону заряжаться
  минуту.
- Если `samloader` падает с таймаутом handshake — отключите/переподключите USB
  и повторите. `samloader detect` или `odin4 -l` должны показать устройство;
  как запасной USB-backend попробуйте `samloader flash --wait --usb-backend vcom ...`.

**Шаг 2 — выберите: быстрое восстановление Arch (без стирания) или полный сток.**

- **Быстрое восстановление Arch** (плох только загрузочный образ, `userdata`
  цел): из Download Mode прошейте только проверенный образ в `RECOVERY`:

  ```sh
  samloader flash --wait -p RECOVERY artifacts/recovery-omamobile-stable-all-final.img
  # или: artifacts/recovery-omamobile-binfmt-20261217.img
  ```

  `userdata` не стирается; после загрузки проверьте SHA-256. BCB `boot-recovery`
  в `misc` оставьте, чтобы ABL продолжал грузить `sda24`.
- **Полный возврат на сток** (рекомендуется для чистого Android или если
  сломана цепочка загрузки/`vbmeta`): используйте полный пакет стоковой
  прошивки **SM-G780G (r8q)**. Проверенная эталонная прошивка:
  `G780GXXU3CVC2` / `G780GOXM3CVC1` (Android 12, загрузчик U3), файлы `BL`,
  `AP`, `CP` и `CSC` (или `HOME_CSC`) `.tar.md5`. Никогда не прошивайте
  прошивку другой модели; более новую ревизию загрузчика откатить нельзя.

  Проверенная прошивка была скачана из Samsung FUS через `samloader 2.2.0`
  (в репозитории и Релизах не зеркалируется). Источник/версия:
  `G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2`, регион `SER`
  (Россия), `G780GXXU3CVC2_SER.zip` (6 901 412 814 байт); зеркала для
  браузера:
  [SamMobile SM-G780G / SER](https://www.sammobile.com/samsung/galaxy-s20-fe/firmware/SM-G780G/SER/)
  и [SamFrew SM-G780G](https://samfrew.com/model/SM-G780G/).

  ```sh
  samloader check-update --model SM-G780G --region SER --all
  samloader download \
    --model SM-G780G --region SER \
    --version "G780GXXU3CVC2/G780GOXM3CVC1/G780GXXU3CVC2/G780GXXU3CVC2" \
    -o G780GXXU3CVC2_SER.zip
  mkdir -p stock_CVC2 && unzip -o G780GXXU3CVC2_SER.zip -d stock_CVC2
  cd stock_CVC2
  ```

**Шаг 3 — очистите постоянный BCB в `misc`.**

После установки Arch/Lineage в `misc` лежит BCB `boot-recovery`, из-за которого
стоковый ABL всегда грузит раздел `recovery`. Если прошить сток, не очистив
BCB, стоковый Android может вместо системы постоянно грузить стоковую recovery.
Очистите BCB из root-ADB LineageOS Recovery (при необходимости прошейте
Lineage recovery + vbmeta из Download Mode по §4, загрузите `Vol-Up + Power` и
включите `Advanced -> Enable ADB`):

```sh
adb shell 'dd if=/dev/zero of=/dev/block/by-name/misc bs=32 count=1 conv=notrunc && sync'
```

Затем перезагрузите телефон в Download Mode (`adb reboot download` или
комбинацией клавиш выше).

**Шаг 4 — проверьте и прошейте полный сток.**

Сначала проверьте MD5. Выполняйте из каталога `stock_CVC2/` с распакованными
файлами; эталонные имена:

```text
BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5
AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5
CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5
CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
HOME_CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

Проверьте MD5 и прошейте все четыре части через `samloader 2.2.0` (точная
команда для SM-G780G / SER; `CSC_*` — полное стирание, `HOME_CSC_*` — сохранить
данные):

```sh
samloader verify-md5 \
  BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5

samloader flash --wait \
  -b BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -a AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  -c CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -s CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5
```

На эталонном телефоне полная прошивка стока была проверена через `odin4` теми же
четырьмя файлами:

```sh
DEV=$(odin4 -l 2>/dev/null | head -n 1); echo "$DEV"
odin4 \
  -b BL_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -a AP_G780GXXU3CVC2_G780GXXU3CVC2_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT_meta_OS12.tar.md5 \
  -c CP_G780GXXU3CVC2_CP21801454_MCL23837849_MQB49829905_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -s CSC_OXM_G780GOXM3CVC1_CL23796736_QB49679091_REV00_user_low_ship_MULTI_CERT.tar.md5 \
  -d "$DEV"
```

`CSC_...` — полное стирание (чистый сток); `HOME_CSC_...` — только если вы
сознательно хотите сохранить `userdata`. Odin3/Odin4 GUI или Heimdall можно
использовать с теми же четырьмя слотами BL/AP/CP/CSC. Не отключайте USB во
время прошивки и не прошивайте только `AP` — нужны все четыре части. Если имена
файлов немного отличаются, подставьте точные пути вместо масок.

**Шаг 5 — первый запуск стока.**

Телефон автоматически перезагрузится; первый запуск Android занимает 5–10 минут.
Если он завис на логотипе Samsung или в стоковой recovery, загрузите стоковую
recovery, сделайте **Factory data reset** и перезагрузитесь. Если FRP спросит
ранее синхронизированный Google-аккаунт, используйте его. Загрузчик остаётся
разблокированным (оранжевое предупреждение); не блокируйте его обратно, пока
телефон не станет на 100% стоковым и вы не готовы к ещё одному полному
стиранию. Чтобы позже вернуться на Arch, повторите эту инструкцию с §3.

### 11.5 Типовые проблемы

| Симптом | Вероятная причина | Решение |
| --- | --- | --- |
| `adb devices` пуст в recovery | ADB не включён или завис сервер | `Advanced -> Enable ADB`; `adb kill-server && adb devices` |
| Download Mode не виден | Неверный момент нажатия/порт/кабель | Заново войдите в Download Mode; проверьте `04e8:685d` в `lsusb`; другой порт/кабель без хаба |
| `samloader` timeout handshake | Зависшая USB-сессия / параллельный флешер | Отключите USB, заново войдите в Download Mode, запускайте один флешер (`samloader flash --wait ...`) |
| ABL уходит в Download Mode с красным текстом | Неверный раздел (`boot`), битый образ, locked bootloader или vbmeta | Проверьте SHA-256/размер `82694144`; пишите только в `RECOVERY`/`sda24`; прошейте Lineage `vbmeta.img`; убедитесь, что загрузчик разблокирован |
| Чёрный экран, нет SSH и gadget | Нет модулей/прошивки или rootfs распакован не полностью | Зайдите в Lineage recovery/аварийный шелл; проверьте `/mnt/rootfs/lib/modules/7.3.0-rc6-omamobile-push1/msm.ko` и `.mbn`; повторите §6.3–6.5; `depmod -a 7.3.0-rc6-omamobile-push1` |
| `Permission denied (publickey)` по SSH | Ключ не установлен или неверный пользователь/ключ | Повторите §6.6 со своим `~/.ssh/id_ed25519.pub`; проверьте `/root/.ssh/authorized_keys`; используйте `-i ~/.ssh/id_ed25519` |
| Нет интернета на телефоне через USB | Не настроен IP/NAT хоста | Назначьте `172.16.42.2/24` на USB-интерфейс хоста и правила NAT (§9.1) |
| Ошибки подписи/часов в `pacman` | Часы на 1970 / устаревшая связка ключей | `timedatectl set-ntp true` или `date -u -s @<epoch-хоста>`; `pacman-key --init && pacman-key --populate archlinuxarm` |
| `pacman` 404 или ошибки `[aur]` | Устаревшее зеркало / в ALARM нет AUR | Обновите `/etc/pacman.d/mirrorlist`; закомментируйте `[aur]` в `/etc/pacman.conf` |
| `EXT4-fs error` после сбоя питания | Грязная ФС | Обычная загрузка сама запускает `e2fsck`; если не вышло — §11.3 telnet; не делайте hard reset |
| Только simpledrm / нет GPU | Нет модулей или прошивки | Установите подходящий архив модулей, `.mbn`, выполните `depmod`; проверьте по §10 |

## 12. Безопасность и очистка

- После первого входа задайте надёжные пароли `root` и `coshick`; ключ в
  `authorized_keys` — ваш основной способ доступа.
- Аварийный telnet-шелл на `172.16.42.1:23` не имеет аутентификации by design
  (только USB gadget). Не оставляйте телефон подключённым к недоверенным
  USB-портам в аварийном режиме; после настройки удалите временные файлы.
- Никогда не коммитьте приватные RSA/AVB-ключи, стоковые прошивки, `.mbn`,
  бэкапы разделов, личные конфиги, Wi-Fi-пароли и VPN-конфиги. Каталог
  `rootfs/` в репозитории очищен — поддерживайте его таким.
- Проверенная эталонная сборка и все контрольные суммы описаны в
  [`README.ru.md`](README.ru.md), [`reference/README.md`](reference/README.md)
  и [`boot/README.md`](boot/README.md).
- Это неофициальный общественный проект, не связанный с Samsung, Qualcomm,
  Google или Arch Linux; полный отказ от ответственности — в
  [`README.ru.md`](README.ru.md) §12. Прошивка выполняется на ваш страх и риск.
