# Radio Medved — Omarchy Bar Widget

Виджет для верхней панели **Omarchy (Quickshell)**, позволяющий слушать прямой эфир [Radio Medved](https://radiomedved.ru) (320 kbps) прямо с рабочего стола.

## Возможности
- **Значок медведя** на верхней панели Omarchy.
- **Левый клик (ЛКМ):** открывает компактное окно с обложкой текущего трека, исполнителем, названием композиции, кнопкой запуска/остановки и ползунком громкости.
- **Правый клик (ПКМ):** открывает официальный сайт `https://radiomedved.ru` в браузере.
- **Колёсико мыши:** плавно регулирует громкость потока (`±5%`) как по иконке на панели, так и внутри окна.

## Зависимости
Для работы плеера и регулировки громкости требуются `mpv` и `socat`:
```bash
sudo pacman -S mpv socat
```

## Установка

### Через Omarchy CLI
```bash
omarchy plugin install https://github.com
omarchy plugin enable io.github.kjubas.radio-medved
omarchy bar put io.github.kjubas.radio-medved --section right
```

### Вручную
```bash
git clone https://github.com ~/.config/omarchy/plugins/io.github.kjubas.radio-medved
omarchy plugin enable io.github.kjubas.radio-medved
omarchy bar put io.github.kjubas.radio-medved --section right
```

---
Спасибо [https://radiomedved.ru](https://radiomedved.ru)
