# Draft: Let mods add their own creative inventory tabs

ローカルの下書き。Issue・PR は未投稿。

## English

**Title:** `[feat] Let mods add their own creative inventory tabs`

### Area

Host / MC 26.4.1

### Marrow version or commit checked

Marrow 0.3.3, built from `2f062542`, on standalone Minecraft 26.4.1 with Windows x64 and JDK 25. I also checked the relevant host source at `3c5b2c1c`.

### Problem and use case

It would be nice if Marrow mods could have their own creative inventory tabs, like you often see in Forge, NeoForge, and Fabric mods. When trying out a mod or building in Creative mode, players could open its tab, see what it adds, and pick up its items and blocks without looking up IDs or typing commands.

I verified in-game that `/give` can put a registered mod item in the hotbar. I couldn’t find a supported way to register a custom tab in the 26.4.1 host. That part is based on reading the source, not on an in-game test with a pack that declares a tab.

### Proposed design

Let a mod give its tab a name and icon and choose which items and blocks appear in it. Show the tab alongside the vanilla tabs and let players pick up items the same way they do in any other creative tab.

This is a request for the same player experience in standalone Marrow, not compatibility with another loader. If the existing MCNT creative tab definitions can support it, they seem like a good starting point.

### Capability / ABI impact

Unsure. No new capability or runtime SDK call is requested. Whether the MCNT schema needs to change depends on how tabs and their items can be linked when packs are fused.

### Alternatives considered

`/give` is useful for testing, but it requires knowing the item ID and doesn’t give players a way to browse a mod’s content. A separate mod UI would duplicate something Minecraft already has.

### Related issues, `plan.md` milestones, or open questions

#127 is related to custom content registration on 26.4.1. #123 and #139 cover reading and interacting with a menu that’s already open, not adding tabs to the creative inventory.

Should items in a mod’s tab also appear in vanilla creative search by default? The tab itself would be useful even if search behavior is decided separately.

### Are you planning to open a PR?

No

### Checklist

- [x] I searched existing issues, PRs, and `plan.md` for duplicates.
- [x] This fits standalone vanilla Minecraft 26.4.1 (no Forge, NeoForge, Fabric, Quilt, Mixin, or ASM shims).

## 日本語訳

**タイトル:** `[feat] Mod ごとに独自のクリエイティブタブを追加できるようにしたい`

### 対象領域

Host / MC 26.4.1

### 確認した Marrow のバージョンまたはコミット

`2f062542` からビルドした Marrow 0.3.3 を、Windows x64・JDK 25 の環境で、スタンドアロンの Minecraft 26.4.1 上で確認しました。関連するホストのソースは `3c5b2c1c` でも確認しました。

### 困っていることと用途

Forge、NeoForge、Fabric の Mod でよく見るような、Mod ごとのクリエイティブタブが Marrow にもあると嬉しいです。Mod を試したりクリエイティブモードで建築したりするときに、タブを開いて何が追加されたかを見渡し、ID を調べたりコマンドを打ったりせずにアイテムやブロックを取れるようになります。

登録済みの Mod アイテムが `/give` でホットバーに入ることは実機で確認しました。一方、26.4.1 のホストで独自タブを登録する方法は見つかりませんでした。この点はソースを読んで確認したもので、タブを定義したパックでの実機検証はまだしていません。

### 提案する仕様

Mod がタブの名前とアイコンを指定し、どのアイテムやブロックを載せるか選べるようにします。バニラのタブと並べて表示し、他のクリエイティブタブと同じ操作でアイテムを取れるようにしたいです。

他のローダーとの互換性ではなく、スタンドアロンの Marrow でも同じ使い勝手が欲しい、という要望です。既存の MCNT のクリエイティブタブ定義で対応できるなら、そこから始めるのがよさそうです。

### ケーパビリティ・ABI への影響

未確定です。新しいケーパビリティや実行時 SDK の呼び出しは求めていません。MCNT のスキーマ変更が必要かどうかは、パックを `fuse` するときにタブとアイテムの関連付けをどう扱えるか次第です。

### 検討した代替案

`/give` はテストに便利ですが、アイテム ID を知っている必要があり、Mod の追加内容を一覧から探せません。Mod 独自の画面を作ると、Minecraft にすでにあるクリエイティブ画面と機能が重複します。

### 関連 Issue・マイルストーン・相談したいこと

[#127](https://github.com/MarrowMC/marrow/pull/127) は 26.4.1 での独自コンテンツの登録に関係します。[#123](https://github.com/MarrowMC/marrow/issues/123) と [#139](https://github.com/MarrowMC/marrow/pull/139) は、すでに開いているメニューを読み取ったり操作したりする機能で、クリエイティブ画面にタブを追加するものではありません。

Mod のタブに載せたアイテムは、バニラのクリエイティブ検索にも標準で出すべきでしょうか？ 検索の挙動は別途決めるとしても、タブ本体だけで十分役立つと思います。

### PR を出す予定はありますか？

いいえ。

### チェックリスト

- [x] 既存の Issue・PR・`plan.md` に重複がないか確認しました。
- [x] スタンドアロンのバニラ Minecraft 26.4.1 を対象とし、Forge、NeoForge、Fabric、Quilt、Mixin、ASM の互換レイヤーは求めていません。
