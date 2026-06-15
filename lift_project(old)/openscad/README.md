# OpenSCAD Elevator Panel

這裡提供一個可參數化的 `2 x 32` 電梯面板模型，預設包含：

- 64 個圓形按鍵開孔
- 6 個面板固定孔
- 背面 ESP32 維修腔體
- 獨立可列印的背蓋
- 預設樓層標示 `1-64`

## 檔案

- `elevator_panel_2x32.scad`

## 使用方式

打開 `elevator_panel_2x32.scad` 後，先調整最上方參數：

- `render_mode = "assembly"`：組裝預覽
- `render_mode = "panel"`：只輸出面板本體
- `render_mode = "cover"`：只輸出 ESP32 背蓋

## 建議優先確認的尺寸

- `button_hole_diameter`
- `column_pitch`
- `row_pitch`
- `panel_thickness`
- `esp32_board_size`
- `esp32_usb_cutout`

如果你用的不是標準 ESP32 DevKit，請先量測實板尺寸再改 `esp32_board_size`。

## 目前預設假設

- 按鍵為圓形開孔，直徑 `14 mm`
- 兩欄中心距 `30 mm`
- 上下中心距 `18 mm`
- 面板厚度 `4 mm`
- ESP32 板尺寸約 `55 x 28 x 14 mm`

依這組參數，整塊面板會很長，接近真實電梯面板比例。列印前請先確認你的印表機成形尺寸是否足夠。

## 後續建議

如果你下一步要真的落地到硬體，我建議再補這三件事：

1. 把你實際要用的按鍵型號尺寸告訴我，我可以把孔型改成正方孔、卡扣孔，或加入止轉平邊。
2. 把 ESP32 的實際板型告訴我，我可以把固定方式改成螺絲柱、滑軌或卡扣。
3. 如果你的列印平台放不下整塊面板，我可以幫你改成可拼接分段版。
