# Marrow 版 YajuSenpai の作業引き継ぎ

更新: 2026-12-24

## 現行: Minecraft 26.4.1

- 公式 Marrow `2f062542`（0.3.3 / SDK v3）は `C:/Dev/Repos/Games/Minecraft/MarrowMC/local-dev/official-2f06254`。現行パックは [ビルド手順](../README.md#ビルド) に従って作る
- 26.4.1 用の新規ゲームディレクトリで検証する。下記の 1.21.1 インスタンス・旧スモークシナリオ・MVMAP は使わない
- クリエイティブタブは、公式ホストにタブの登録と一覧への掲載経路が加わるまで保留。1.21.1 のホスト側試作は fork の `feat/creative-tabs`、顔アイコンのモデルと検証シナリオはこの作業ツリーに残している

以下は 1.21.1 の作業記録。現行版の起動・ビルド手順ではない

## 再開時に読むもの

- [Marrow 版 README](../README.md) は機能、ビルド、スモークテストの入口
- [TODO](../../TODO.md) は未移植機能と残りの実機検証
- [Prism 描画切り分けメモ](prism-render-check.md) は同じインスタンスでパックだけを切り替える手順
- Marrow 本体を変更するときは、先に本体リポジトリの `AGENTS.md` と関連仕様を読む 本体の検証は一時ゲームディレクトリで行い、普段の Prism に検証ビルドを入れない

## リポジトリの状態

| リポジトリ | ローカルパス | 既定ブランチ | 専用タブのブランチ |
| --- | --- | --- | --- |
| YajuSenpai | `C:/Dev/Repos/Games/Minecraft/YajuSenpai-marrowmc` | `master` (`a53c9e4`) | `feat/creative-tabs` (`f65548e`) |
| Marrow fork | `C:/Dev/Repos/Games/Minecraft/marrow` | `main` (`51d61c5b`) | `feat/creative-tabs` (`5452fcd5`) |

引き継ぎ時点で Marrow はクリーンな `main`、YajuSenpai は `feat/creative-tabs` に背景と顔アイコンの試作差分が残っている
Marrow の背景試作は `5452fcd5` として fork に push 済み タブ本体と互換性修正までの区切りは `6e4536fb`
作業前に `git status --short --branch` と `git log -1 --oneline` を両方で確認する 既存差分を捨てたりリモート履歴を書き換えたりしない
上流 PR の作成・送信はユーザーが行う

## クリエイティブタブの次の作業

1. タブ本体の範囲は 1.21.1 のページ送り・独自タブ登録・掲載まで 背景機能とは分けて扱う
2. 背景は、Marrow のタブ定義で任意のリソース ID を明示する方式を別変更として検討する 未指定ならバニラの背景を使い、描画は既存の `CreativeModeTab.Builder.backgroundTexture` に任せる
3. 任意 ID に対応したら、YajuSenpai で `yajusenpai:textures/gui/container/creative_inventory/tab_yjsnpi.png` を指定し、`yajusenpai:icon` を顔アイコンに使う 命名規約は試作であり正式仕様にはしない
4. 専用ページの背景・顔アイコン・原石取得と、バニラタブの見た目を再確認する 日本語画面、全アイテムの目視、実機の文字入力による検索は未確認

1.21.1 の試作は全19 Mod入りで `creative-tab` が16/16通過し、サーバーログで原石のクリック取得を確認済み
既存のヘッドレス環境ではバニラの文字入力を使う検索に制約がある Marrow の障害台帳で `BLK-028` を参照

## ローカルビルドと実機検証

- セットアップ先は `C:/Dev/Portable/MarrowMC-Setup`
- `marrow/scripts/build.ps1` の `-SdkRoot` と `-MarrowExe` で試す SDK と CLI を明示する `-WithPrismMods` は17種の Marrow Mod と YajuSenpai、補助 Mod をまとめる
- 機能ブランチを検証するときは CLI・SDK・ランタイム DLL・agent/bridge JAR・MVMAP の版を揃える
- `marrow/scripts/smoke.ps1 -Scenario creative-tab` は `-RuntimeDll`、`-AgentJar`、`-Mvmap` で検証ビルドを指定できる 画像と `YJPASS_creative_tab_pickup` の両方を確認する
- 背景試作のビルド、パック、比較画像は `C:/Dev/Portable/MarrowMC-Setup/creative-tabs-style` にある 手元の成果物であり、新規セッションでは存在とハッシュを確認する

## 普段の Prism 環境

- インスタンスは `E:/Game/Minecraft/instances/Marrow 1.21.1` 普段は既定ブランチのコードを使いたいというユーザーの指定がある
- 最新確認では稼働用パックは19 Modでダイジェスト正常、試作用 `marrow.mvmap` の JVM 上書き指定はない ただし以前戻した既定ブランチ成果物とはハッシュが異なるため、現在のパックのビルド元は断定しない
- 元の構成と背景試作の退避先は各インスタンス内の `marrow-backup-20261223-creative-style` と `marrow-backup-20261224-styled`
- Prism の操作を頼まれた場合は既存インスタンスを使い、コピーは作らない ゲームを閉じてからパックを切り替え、復旧用に退避する Mod を外した状態で普段のワールドは開かない
