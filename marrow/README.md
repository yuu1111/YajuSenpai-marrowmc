# Marrow 版 YajuSenpai

Minecraft 1.21.1 向けに、ヤジュニウムと野獣先輩の素材、鉱石、素材ブロック、5種の道具と4部位の防具を追加する
建材には原木・板材・石・深層岩、青・緑・赤の発光ブロックがある
鉱石を適切なツルハシで掘ると原石が落ちる 原石をかまどか溶鉱炉で精錬し、インゴットと棒で対応する道具を作る
原石またはインゴット9個を素材ブロックにまとめて戻せる インゴットと塊も1対9で相互に変換できる
アイコンは既存の Fabric／NeoForge 版と同じ素材をビルド時に参照する
防具は装備スロットに入れると防御値が付く 着用時の見た目は Marrow 1.21.1 の制約で鉄防具を使い、手に持って右クリックする装備方法は未確認
馬鎧、階段・ハーフブロック、鉱石・樹木の自然生成、幸運とシルクタッチ固有のドロップ、野獣先輩装備固有の効果はまだ含まない
装備は独自タブではなく、既存のクリエイティブカテゴリに振り分けられる
道具の採掘用データはクラフト時に付く 道具固有の耕作・樹皮剥ぎ・道づくりは未移植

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

[鉱石加工テスト](test-ore-loop.ps1)は、新規ワールドで採掘と原石回収、かまど精錬、素材の圧縮と分解、装備のクラフト、斧の耐久消費、防具の保護、原木と板材の基本操作を確認する
各操作の成否はゲーム内のブロック状態と所持品や容器の中身から判定する

```powershell
pwsh -File ./marrow/test-ore-loop.ps1 -SetupRoot <Marrowのセットアップ先> -Pack <パックのパス> `
    -Prism <Prismのデータフォルダ> -Java <Java 25の実行ファイル> -OutputDir <結果の出力先>
```
