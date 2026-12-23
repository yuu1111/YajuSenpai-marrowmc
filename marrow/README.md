# Marrow 版 YajuSenpai

Minecraft 1.21.1 向けに、ヤジュニウムと野獣先輩の原石・インゴット・塊、鉱石と深層鉱石、素材ブロック、ツルハシ、剣を追加する
鉱石を適切なツルハシで掘ると原石が落ちる 原石をかまどか溶鉱炉で精錬し、インゴットと棒で対応する道具を作る
原石またはインゴット9個を素材ブロックにまとめて戻せる インゴットと塊も1対9で相互に変換できる
アイコンは既存の Fabric／NeoForge 版と同じ素材をビルド時に参照する
鉱石の自然生成、幸運とシルクタッチ固有のドロップ、野獣先輩装備固有の効果はまだ含まない

## ビルド

Blood と Marrow を用意した環境の Visual Studio Developer PowerShell から実行する
既存の出力ファイルは上書きしない

```powershell
pwsh -File ./marrow/build.ps1 -SetupRoot C:/Dev/Portable/MarrowMC-Setup -Output C:/Dev/Portable/MarrowMC-Setup/yajusenpai.clot
```

Vessel・JEI・Bloodstream と同梱する場合は `-WithPrismMods` を加える

## 動作確認

検証用ワールドでチートを有効にして `/give @s yajusenpai:yjnium_ingot` を実行し、手に持ったときの名前とアイコンを確認する
[スモークシナリオ](smoke.json)は `marrow mc-driver --mc 1.21.1 --scenario <シナリオのパス> --clot <パックのパス> --require-runtime --out-dir <出力先>` で実行する
出力した画像で名前とアイコンを確認する テスト用ワールドは普段のセーブから分離される

[鉱石加工テスト](test-ore-loop.ps1)は、新規ワールドでサバイバル採掘と原石の回収、両素材のかまど精錬、素材の圧縮と分解、ツルハシと剣のクラフトを確認する
各操作の成否はゲーム内のブロック状態と所持品や容器の中身から判定する

```powershell
pwsh -File ./marrow/test-ore-loop.ps1 -SetupRoot <Marrowのセットアップ先> -Pack <パックのパス> `
    -Prism <Prismのデータフォルダ> -Java <Java 25の実行ファイル> -OutputDir <結果の出力先>
```
