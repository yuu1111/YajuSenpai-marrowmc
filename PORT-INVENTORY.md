# 段階0 — 移植機能の棚卸し

[ロードマップ](ROADMAP.md)に沿って、元Modの主要機能を実装段階に割り当てる 基準はコミット `3a11e009f82ac5a41457db6a419978c3a05ffacc` の Fabric／NeoForge 版（Minecraft 1.21）、移植先は Windows の Prism Launcher で動かす Marrow 版（Minecraft 1.21.1）

表の代表例は、実装方針を決めるための参照先であり、全IDの一覧や全挙動の比較表ではない 元版の不具合や細かな数値差は再現対象とせず、入手して使えることと、プレイに影響する差分を確認する

## 段階別の機能と依存関係

| 段階 | 機能群 | 元版の代表例と依存関係 |
| --- | --- | --- |
| 1 | 2系統の素材アイテム | ヤジュニウムの `yjnium_ingot`、`raw_yjnium`、`yjnium_nugget` と野獣先輩の `yajusenpai_ingot`、`raw_yajusenpai`、`yajusenpai_nugget` の6点だけを登録する [登録](common/src/main/java/net/morimori0317/yajusenpai/item/YJItems.java#L24-L29)、[元のアイコン](common/src/main/resources/assets/yajusenpai/textures/item)、[日本語](common/src/main/resources/assets/yajusenpai/lang/ja_jp.json)、[英語](common/src/main/resources/assets/yajusenpai/lang/en_us.json)を参照する 新規ワールドでコマンドなどを使って入手し、採掘・レシピ・装備・音・専用タブはこの段階に含めない |
| 2 | 鉱石・建材・基本レシピ | [鉱石と原石ブロック](common/src/main/java/net/morimori0317/yajusenpai/block/YJBlocks.java#L77-L108)、`bb` などの背景素材、原木から板材・ハーフブロック・階段への加工を移す 代表経路は「設置した鉱石を掘る → 原石を得る → かまどや溶鉱炉で精錬する → 装備を作る」 [ドロップ](common/src/main/java/net/morimori0317/yajusenpai/data/YJBlockLootTableProvider.java#L103-L106)と[レシピ](common/src/main/java/net/morimori0317/yajusenpai/data/YJRecipeProvider.java#L120-L206)を参照する 鉱石と樹木の自然生成は段階5 |
| 2 | 基本装備とクリエイティブ | [両素材の道具・武器・防具・馬鎧](common/src/main/java/net/morimori0317/yajusenpai/item/YJItems.java#L31-L69)を登録し、代表例のヤジュニウムのツルハシと防具で採掘・装着を確認する [クリエイティブタブ](common/src/main/java/net/morimori0317/yajusenpai/item/YJCreativeModeTabs.java)から材料と装備を入手できるようにする 野獣先輩装備固有の挙動は段階3 |
| 3 | 食べ物・ポーション・特殊装備 | [アイスティー](common/src/main/java/net/morimori0317/yajusenpai/item/IceTeaItem.java)の効果、[昏睡・野獣化などの醸造](common/src/main/java/net/morimori0317/yajusenpai/alchemy/YJPotions.java#L46-L56)、ジャガイモ先輩の栽培と加熱、ソフトスマートフォンや野獣先輩装備の固有挙動を移す [コアのクラフト](common/src/main/java/net/morimori0317/yajusenpai/data/YJRecipeProvider.java#L104-L118)には `yj_star` とデカ枕などが必要で、[邪剣の鍛冶](common/src/main/java/net/morimori0317/yajusenpai/data/YJRecipeProvider.java#L269-L271)にはコアと野獣先輩の剣を使う 星やジャガイモの敵からの入手は段階4、リンゴや薔薇の自然入手は段階5と接続する |
| 3 | エンチャント・音・特殊ブロック | [課長こわれる・ガバ穴ダディー・KYNの定義](common/src/main/java/net/morimori0317/yajusenpai/enchantment/YJEnchantments.java)と[耐久値・在庫・被ダメージに応じた処理](common/src/main/java/net/morimori0317/yajusenpai/server/handler/ServerHandler.java#L161-L294)を分けて確認する ブロック群は[YJ_BLOCKS と NON_YJ_BLOCKS](common/src/main/java/net/morimori0317/yajusenpai/block/YJBlocks.java#L124-L161)を起点に、石切台でのバリエーション変換、[目力先輩ブロック](common/src/main/java/net/morimori0317/yajusenpai/block/MedikaraBlock.java)のレッドストーン音、[デカ枕](common/src/main/java/net/morimori0317/yajusenpai/blockentity/BigPillowBlockEntity.java)と昏睡・姿勢の連動を代表例とする 爆発・増殖ブロックはタイマーやランダムティック、音は[音声定義](common/src/main/resources/assets/yajusenpai/sounds.json)と組み合わせる |
| 4 | エンティティと自然入手 | [課長猫の登録](common/src/main/java/net/morimori0317/yajusenpai/entity/YJEntityTypes.java)と[課長猫の行動・繁殖・鳴き声](common/src/main/java/net/morimori0317/yajusenpai/entity/KatyouCat.java)を移す スポーンエッグで先に動作を確認し、元版の[専用ディメンション内の猫の置換](common/src/main/java/net/morimori0317/yajusenpai/mixin/EntityTypeMixin.java#L13-L20)は段階5でつなぐ [既存Mobの装備とドロップ設定](common/src/main/java/net/morimori0317/yajusenpai/entity/YJSpawn.java)、[行商人の取引](common/src/main/java/net/morimori0317/yajusenpai/entity/YJVillagerTrades.java)、[既存の戦利品への追加](common/src/main/java/net/morimori0317/yajusenpai/server/level/YJLootTables.java)、[ボスからの星のドロップ](common/src/main/java/net/morimori0317/yajusenpai/handler/CommonHandler.java#L81-L84)も通常プレイの入手経路として扱う |
| 4 | クライアント演出 | [レンダラー・パーティクルの登録](common/src/main/java/net/morimori0317/yajusenpai/client/YajuSenpaiClient.java)を参照し、課長猫の外見、ブロックやアイテム固有の描画、姿勢の演出、[絵画](common/src/main/java/net/morimori0317/yajusenpai/entity/decoration/YJPaintingVariants.java)、[パーティクル](common/src/main/java/net/morimori0317/yajusenpai/client/particle/YJClientParticleProviders.java)を移す 昏睡・枕の状態は段階3、ポータル表示は段階5の操作と合わせる |
| 5 | 自然生成・構造物・移動 | [専用バイオーム](common/src/main/java/net/morimori0317/yajusenpai/server/level/dimension/YJBiomes.java)に2系統の鉱石・木・草花を生成し、[既存バイオームへのブロック鉱脈の追加](common/src/main/java/net/morimori0317/yajusenpai/server/level/dimension/YJBiomeModifications.java)も扱う [野獣邸の配置](common/src/main/java/net/morimori0317/yajusenpai/server/level/structure/YJHousePieces.java)は [元の構造物テンプレート](common/src/main/resources/data/yajusenpai/structure/yj_house.nbt)を読み込み、テンプレートにはドアとポータルのブロックIDが含まれる [ポータルの遷移](common/src/main/java/net/morimori0317/yajusenpai/block/YJPortalBlock.java#L46-L79)は[専用ディメンション](common/src/main/java/net/morimori0317/yajusenpai/server/level/dimension/YJDimensions.java)とオーバーワールドをつなぐ 実際の入口への到達、着地点と帰路は実機で確認する |
| 6 | 統合と配布 | [元版の初期化](common/src/main/java/net/morimori0317/yajusenpai/YajuSenpai.java)と[昏睡・睡眠の同期](common/src/main/java/net/morimori0317/yajusenpai/networking/YJPackets.java)を参照して、登録ID・日英表示・必要な同期を見直す Vessel・JEI・Bloodstream と同居する新規ワールドで入手から利用までを確認し、導入・更新手順とプレイヤー向けの差分を整理する 元コードのライセンスと画像・音声の利用条件は別々に確認する |

## SDKの先行調査

単純な素材は SDK の MCNT 自動出力を使う 段階1では対象環境で配布物を読み込ませ、登録ID、日英の名前、アイコンが揃うことを確かめる 下表は残りの段階を見積もるための調査項目で、SDKの未対応を確認した一覧ではない

| 調べる時期 | SDKで確認すること | 足りない場合の扱い |
| --- | --- | --- |
| 段階2の前 | MCNTでブロック・装備・馬鎧をどこまで定義できるか、バニラ形式のレシピ・採掘タグ・戦利品テーブルを同梱できるか、クリエイティブタブへ追加できるか | データで表現できる登録を先に通し、装備固有の挙動とは分ける |
| 段階3の前 | Blood から使用・攻撃・被ダメージ・耐久値変更・隣接更新・ティックを扱えるか、醸造・効果・エンチャント・音を登録できるか、ブロック状態やアイテムの追加状態を保存・同期できるか | まず標準の状態やイベントで同じ遊び方にできるか試し、新しいSDKフックが必要なものだけ切り出す |
| 段階4の前 | カスタムエンティティの属性・行動・スポーンエッグ・描画を登録できるか、既存Mobの生成や戦利品、行商人の取引に追加できるか、クライアント側でモデル・姿勢・音・絵画・パーティクルを扱えるか | 課長猫の登録と既存Mobの変更を分け、自然入手の一部が難しければ先に他の入手経路を通す |
| 段階5の前 | バニラのワールド生成データと構造物NBTを読み込めるか、既存バイオームへ生成物を追加できるか、接触したプレイヤーを別ディメンションの安全な位置へ移し、往復・再ログインできるか | ポータルの描画と移動を分け、まず簡素な表示でも到達と帰還が成立する方式を調べる |

各調査では「そのまま使える」「代替できる」「SDK改修が必要」を確認結果に応じて分ける SDK改修が必要な項目は別件にし、依存しない機能を先に進める 確認は表の代表経路を優先し、アイテムの入手・使用などの基本動作を機能群ごとにテストする 保存や同期は必要に応じて追加し、元版との挙動の総当たり比較はしない
