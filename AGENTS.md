# 菅原研究室ホームページ — AI 編集ルール

このファイルは、このリポジトリを編集するすべての AI(Gemini / GitHub Copilot / Claude など)と人のためのルール。

京都工芸繊維大学 集積材料・異相界面科学研究分野 菅原研究室のホームページ。
Astro で静的サイトを生成し、GitHub Actions で研究室のサーバーへ配信する。
**データ(原稿)はすべて `src/content/` にあり、ここが唯一の正本。** HTML を直接書き換えない。
AI が触ってよいのは原則として `src/content/` と `public/uploads/` と `inbox/` だけ。

## 依頼の受け取り方

- `.ai/request.md` があれば、それが今回の依頼(Issue の本文やコメント)。その指示に従う。
- 依頼が「inbox の処理」なら、下の「inbox の処理」に従う。
- 作業が終わったら、何を作成・変更したか、要確認の点は何かを日本語の箇条書きで `.ai/report.md` に書く。
- git の commit / push はしない(ワークフローが行う)。

## ディレクトリ

| 場所 | 中身 | 形式 |
|---|---|---|
| `src/content/news/` | お知らせ 1 記事 1 ファイル | Markdown + frontmatter |
| `src/content/publications/` | 業績 1 件 1 ファイル | YAML |
| `src/content/members/` | メンバー 1 人 1 ファイル | YAML |
| `src/content/research/` | 研究テーマ | Markdown |
| `src/content/facilities/` | 研究設備 1 台 1 ファイル | YAML |
| `src/content/pages/` | 固定ページ(about) | Markdown |
| `public/uploads/YYYY/` | 記事の画像 | jpg / png |
| `inbox/` | 人がメモ・写真・BibTeX を置く場所 | 何でも |

項目の定義(必須・選択肢)は `src/content.config.ts` が正。ここに無い値を入れるとビルドが失敗する。

## お知らせ(news)

ファイル名: `YYYY-MM-DD-英数字の短い名前.md`(例: `2026-10-04-ubicomp.md`)

```markdown
---
title: UbiComp 2026 で1件の発表を行いました
date: 2026-10-04
category: 学会発表   # 学会発表 / 受賞 / 論文 / プレス / 研究活動 / 研究室生活 / お知らせ
image: /uploads/2026/ubicomp.jpg   # 任意
gallery:                           # 任意。本文の下にタイル状に並べる写真
  - /uploads/2026/ubicomp-2.jpg
---

本文(です・ます調、2〜5段落)。
```

- 書き方: です・ます調。誰が・いつ・どこで・何をしたかを最初の段落で書く。誇張しない。
- 学会発表の記事では、対応する業績ファイルが無ければ `publications/` にも追加する。
- 氏名は `src/content/members/` の表記(姓と名の間に半角スペース)にそろえる。
- 書かれていない事実(日付・会場・受賞名など)を推測で補わない。不明な点は本文に書かず、PR の説明に「要確認」として列挙する。

## 業績(publications)

ファイル名: `YYYY-MM-DD-筆頭著者の姓(ローマ字小文字)-連番.yml`(日付不明なら `YYYY-姓-連番.yml`)

```yaml
type: 国内学会        # 論文 / 総説・解説 / 書籍 / 国際学会 / 国内学会 / 招待講演 / 受賞 / その他 / 特許
authors:
  - 桂 章皓
  - 菅原 徹
title: 発表タイトル
venue: 応用物理学会 春季学術講演会(東京都目黒区)
year: 2026
date: 2026-03-16      # 分かる精度で。"2026-03" も可。不明なら書かない
volume_pages: 737, 166868   # 任意
doi: 10.1016/j.apsusc.2026.166868   # 任意。https://doi.org/ は付けない
note: 口頭発表        # 任意(受賞記念講演、注目講演など)
```

- BibTeX が渡されたら 1 エントリ 1 ファイルに変換する。英語論文の著者は BibTeX の表記に従う。
- 同じ業績(タイトル・会議・日付が同じ)がすでにあれば重複して作らない。

## メンバー(members)

ファイル名: `姓-名.yml`(ローマ字小文字、例 `katsura-akihiro.yml`)

```yaml
name: 桂 章皓
name_en: Akihiro Katsura
role: 博士課程   # 教授 / 准教授 / 助教 / 特任教員 / 研究員 / 技術補佐員 / 事務補佐員 / リサーチアシスタント / 博士課程 / 修士課程 / 学部生 / 研究生 / 研究室生(課程不明の元メンバー)
status: 在籍     # 在籍 / 卒業・修了
order: 20        # 小さいほど上
theme: 熱電半導体と金属の接合界面における接触抵抗の評価。   # 任意。研究テーマを一文で(名前の下に表示)
researchmap: https://researchmap.jp/xxxx   # 任意
career:             # 任意。経歴の年表(メンバーページで「経歴 ＋」を押すと開く)
  - { date: 2023年3月, text: 京都工芸繊維大学 工芸科学部 卒業 }
  - { date: 2025年3月, text: 京都工芸繊維大学大学院 修士課程 修了 }
website: https://example.com/   # 任意。個人サイト
societies: 日本セラミックス協会、応用物理学会   # 任意。所属学会
aliases: [ミクッチ ダニエレ]   # 任意。業績の著者欄の別表記(自動で一致しないときだけ)
photo: /uploads/members/katsura-akihiro.jpg   # 任意。顔写真(縦長 4:5 で表示。public/uploads/members/ に置く)
summary_pdf: /uploads/summaries/katsura-akihiro.pdf   # 任意。研究概要のPDF(public/uploads/summaries/ に置く)
```

- メンバーの実績(論文・学会発表・受賞)は、業績ファイルの著者名から自動で集計される。
  日本語名(`name`)・英語名(`name_en`、例 Akihiro Katsura)・頭文字形(A. Katsura)は自動で一致する。
  受賞は `publications/` に `type: 受賞` で登録する(title に賞の名前、venue に授与した学会など、subject に対象の発表タイトル、authors に発表の著者)。
  助成・研究課題・奨学金などは `type: その他` で、title に名称(研究課題名や助成の名前)、venue に提供機関と制度名、subject に対象の研究テーマ(あれば)、authors に関係者(代表者を先頭)、date に開始年月、period に期間を書く。金額は書かない。
  受賞は受賞者本人の実績としてだけ表示される。受賞者は著者欄の1人目とみなす(違う場合は `recipients: [氏名]` を書く)。

- 卒業・修了したメンバーはファイルを消さず `status: 卒業・修了` と `graduated: 2026`(卒業・修了・退職した年)にする。メンバーページでは年ごとにまとめて表示される。
- 進級(学部生→修士課程など)は `role` を書き換える。
- 顔写真・研究概要PDFのファイル名は `姓-名.jpg` / `姓-名.pdf`(メンバーファイルと同じ名前)にする。

## 研究設備(facilities)

ファイル名: `番号-英数字の短い名前.yml`(例 `20-spin-coater.yml`)。写真は `public/images/facilities/` に置く。

```yaml
name: スピンコーター          # 装置名。分からなければ "" (ページには「名称準備中」と出る)
description: ""               # 任意。ひとこと説明
image: /images/facilities/spin-coater.jpg
order: 20                     # 小さいほど前
```

- 型番は書かない。装置名を写真から推測で書かない。依頼に書かれたものだけ入れる。

## inbox の処理

`inbox/` に置かれたものを読み、上のルールで `src/content/` に反映する。

- メモ・箇条書き → お知らせ記事。学会発表なら業績も。
- 写真 → `public/uploads/YYYY/` に英数字のファイル名で移し、記事の `image` や本文から参照。
- BibTeX / 論文リスト → 業績ファイル。
- 新メンバー・卒業の名簿 → メンバーファイル。
- 処理したファイルは inbox から削除する(`README.md` と `.gitkeep` は残す)。
- 判断できないものは変更せず、報告に「要確認」として書く。

## 画像

- 画像は必ず `public/uploads/YYYY/` に英数字のファイル名で保存し、`/uploads/YYYY/xxx.jpg` の形で参照する。
- **Issue やコメントに貼られた画像(`https://github.com/user-attachments/...`)は、自分でダウンロードしたり開いて見たりしない。**
  Issue の本文に書かれているそのアドレスを、そのまま記事の `image:` や本文の `![](アドレス)` に書く。
  プルリクエストができたあと、ワークフローが自動でダウンロードして `public/uploads/YYYY/` に保存し、アドレスを書き換える。
  (画像を開こうとすると AI の上限に達して作業が止まるため)
- 1枚目を `image:`(記事の写真)に、2枚目以降は frontmatter の `gallery:` にリストで書く(本文の下にタイル状に表示される)。
- 上の GitHub の添付画像以外の、外部サイトの画像アドレスは書かない。

## してはいけないこと

- `legacy_url` のある旧記事の削除(旧サイトへのリンクとして使っている)。
- `public/.htaccess` と `.github/workflows/` の変更(頼まれたときだけ)。
- `package-lock.json` を追加・コミットすること(原稿と関係ないため)。
- 個人の連絡先・学籍番号など、公開ページに出すべきでない情報の追加。

## 確認

変更後は `npm run build && npm run check:dist` が通ること(ワークフローでも自動で確認する)。
日付は YAML で `2026-03-16` のように書く。選択肢(category / type / role / status)は上に書いた値以外を使わない。
