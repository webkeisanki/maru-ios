# マル (Maru)

小さなiOSアプリ。「マルを起こす」を押すと、ロック画面にマルのカード、
ダイナミックアイランドに小さいマルが出ます（Live Activity、最大8時間）。
時間帯で姿と一言が変わります。ロック画面・ホーム画面ウィジェット付き。

- SwiftUI / ActivityKit / WidgetKit、iOS 18+
- GitHub ActionsのmacOSランナーで未署名ビルドし、ReleaseにIPAとAltStoreソースを公開
- AltStore Classicでソースを追加してインストール（拡張機能は残すこと）

画像は `assets-b64/` にbase64テキストで置き、CIが `scripts/prepare_assets.py` で復元します。
プロジェクトはXcodeGen（`project.yml`）で生成します。
