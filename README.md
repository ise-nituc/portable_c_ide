# C言語学習用ポータブル開発環境の作成

## 目的

VSCodium と w64devkit を組み合わせ、Windows 上で C 言語のプログラムを作成・実行できるポータブル開発環境を作ります。主にプログラミングの授業での利用を想定しています。

この環境では、通常のインストールやシステムの環境変数（PATH）の変更は不要です。設定後は、エディタ、コンパイラ、拡張機能を一つのフォルダにまとめて持ち運ぶことができます。

- GCC による C 言語（C17）のコンパイル
- clangd によるコード補完とエラー表示
- CodeLLDB によるプログラムの実行とデバッグ
- 日本語の画面表示と UTF-8 に対応した内蔵ターミナル
- Microsoft Teams などを利用した授業での共有（各ライセンスの条件を満たす場合）

本リポジトリでは、作成手順、PowerShell スクリプト、設定ファイルのみを提供します。各ソフトウェアの本体は、公式の配布ページから取得してください。

## 対象環境

- Windows 10 / 11（64 ビット、x64）
- Windows PowerShell 5.1 以降
- 初回のダウンロードと拡張機能の設定時にインターネット接続が必要
- 作業用フォルダに十分な空き容量が必要

## ファイル構成

```text
.
├── README.md
└── src/
    ├── New-W64DevKitLite.ps1
    ├── settings.json
    ├── tasks.json
    └── keybindings.json
```

## 1. w64devkit の軽量版を作成する

### 1.1. ダウンロード

[w64devkit の公式 Releases ページ](https://github.com/skeeto/w64devkit/releases)から、x64 版のファイルをダウンロードし、任意の作業用フォルダに展開します。

展開後、`w64devkit\bin\gcc.exe` が存在することを確認してください。展開時のフォルダ名は、バージョンによって異なる場合があります。

### 1.2. PowerShell スクリプトを実行する

このリポジトリをダウンロード・展開し、そのルートフォルダで PowerShell を開きます。次のコマンドを実行してください。

```powershell
.\src\New-W64DevKitLite.ps1 -Source "C:\work\w64devkit"
```

`C:\work\w64devkit` は、実際の展開先に変更してください。

スクリプトは元のフォルダをコピーし、同じ親フォルダに `w64devkit-lite` を作成します。その後、授業で直接使用しない一部のツール（Vim、CMake、GDB など）の実行ファイルを削除します。GCC 本体、標準ライブラリ、ヘッダファイル、ライセンス文書は残します。

GDB も使いたい場合は、次のように実行してください。

```powershell
.\src\New-W64DevKitLite.ps1 -Source "C:\work\w64devkit" -KeepGdb
```

- 元の w64devkit は変更しません。
- 同じ名前の出力フォルダがある場合は、上書きせずに停止します。
- 最後に簡単な C プログラムをコンパイルして実行し、基本動作を確認します。
- `CLASSROOM-CHANGES.txt` に削除したファイルを記録します。
- 軽量版の容量は元のバージョンによって異なります。最小容量を保証するものではありません。
- ここで作る軽量版は授業用の独自構成であり、公式の w64devkit 軽量版ではありません。

> スクリプトの実行が禁止されている場合は、学校の管理方針を確認してください。内容を確認せずに実行制限を解除しないでください。

## 2. VSCodium に w64devkit を組み込む

1. [VSCodium の公式 Releases ページ](https://github.com/VSCodium/vscodium/releases)から Windows x64 用の ZIP 版をダウンロードします。インストーラ版ではなく ZIP 版を選びます。
2. ZIP を展開し、`VSCodium.exe` があるフォルダを開きます。
3. その中に `data` フォルダを作成します。これによりポータブルモードで使用できます。
4. 手順 1 で作成した `w64devkit-lite` フォルダを `data` の中にコピーします。
5. `VSCodium.exe` を起動します。

この時点で、次のような構成になります。

```text
VSCodium/
├── VSCodium.exe
├── data/
│   └── w64devkit-lite/
│       ├── bin/
│       │   └── gcc.exe
│       ├── include/
│       └── ...（その他の必要なファイル）
└── ...（元の VSCodium のファイル）
```

各ソフトウェアのライセンスや著作権表示も、元の場所に残してください。

## 3. 拡張機能を設定する

VSCodium の拡張機能画面（Ctrl + Shift + X）を開き、以下の拡張機能を検索してインストールします。

| 拡張機能名 | 用途 |
| --- | --- |
| Japanese Language Pack for Visual Studio Code | 日本語表示 |
| clangd | コード補完・エラー表示 |
| CodeLLDB | 実行・デバッグ |

Japanese Language Pack のインストール後、必要に応じて表示言語を日本語に変更し、VSCodium を再起動します。

clangd は拡張機能だけでは動作しません。C ファイルを開いた際に clangd 本体のダウンロードを求められた場合は、案内に従ってダウンロードします。

本リポジトリの設定例では clangd 23.1.0 を使用します。別のバージョンをインストールした場合は、次の手順で実際のパスに合わせてください。

## 4. 設定ファイルをコピーする

VSCodium を完全に終了します。`data\user-data\User` フォルダに、以下の 3 ファイルをコピーします。

| コピー元 | コピー先（VSCodium フォルダ内） |
| --- | --- |
| `src/settings.json` | `data/user-data/User/settings.json` |
| `src/tasks.json` | `data/user-data/User/tasks.json` |
| `src/keybindings.json` | `data/user-data/User/keybindings.json` |

コピー先がない場合は作成してください。既存の設定ファイルがある場合は、上書きする前にバックアップを取ってください。

- `settings.json`：clangd、UTF-8 ターミナル、デバッグの設定
- `tasks.json`：GCC を使って、編集中の C ファイルをコンパイルする設定
- `keybindings.json`：独自のショートカットを設定せず、標準の Ctrl + F5 を使用するための設定

### clangd のパスを確認する

設定例の `clangd.path` は、次のファイルを指しています。

```text
data/user-data/User/globalStorage/
└── llvm-vs-code-extensions.vscode-clangd/
    └── install/23.1.0/clangd_23.1.0/bin/clangd.exe
```

このファイルがない場合は、ダウンロードした clangd.exe を探し、`settings.json` のバージョンやフォルダ名を変更してください。絶対パスではなく、`${env:VSCODE_PORTABLE}`（ポータブル環境の data フォルダ）を利用することで、別の場所に移動しても使えるようにします。

### 完成時の構成

```text
VSCodium/
├── VSCodium.exe
├── data/
│   ├── w64devkit-lite/
│   ├── extensions/
│   └── user-data/
│       └── User/
│           ├── settings.json
│           ├── tasks.json
│           ├── keybindings.json
│           └── globalStorage/
└── ...（元のファイル・ライセンス文書）
```

## 5. 動作確認

VSCodium を再起動し、「フォルダーを開く」からプログラムを保存する作業用フォルダを開きます。VSCodium 本体とは別の場所に作業用フォルダを作ることをおすすめします。

`hello_world.c` を作成し、UTF-8 で保存します。

```c
#include <stdio.h>

int main(void)
{
    printf("こんにちは！\n");
    return 0;
}
```

| 操作 | 内容 |
| --- | --- |
| Ctrl + F5 | コンパイルして実行（デバッグなし） |
| 実行 → デバッグなしで実行 | Ctrl + F5 と同じ操作 |
| Ctrl + Shift + B | コンパイルのみ |
| F5 | コンパイルしてデバッグを開始 |

実行後、VSCodium の内蔵ターミナルに次のように表示されれば成功です。

```text
こんにちは！
```

### うまく動かない場合

- **実行できない：** `data/w64devkit-lite/bin/gcc.exe` の存在と CodeLLDB の有効状態を確認してください。
- **文字化けする：** C ファイルの文字コードを UTF-8 にし、コンパイルし直してください。既存のターミナルを閉じ、新しいターミナルを開いてください。
- **コード補完が動かない：** clangd 本体のパスを確認してください。
- **実行メニューの一部が灰色：** ステップ実行などは、デバッグ中に使用する機能です。
- **設定が反映されない：** コピー先がポータブル環境の `data/user-data/User` であることを確認し、VSCodium を再起動してください。

この設定は、授業用の単一 C ファイルを対象としています。複数の C ファイルをまとめてコンパイルする場合は、別途ビルド設定が必要です。

## 6. ライセンスと再配布について

### 使用するソフトウェア

| ソフトウェア | 主なライセンス | 公式情報 |
| --- | --- | --- |
| VSCodium | MIT | [公式リポジトリ](https://github.com/VSCodium/vscodium) |
| w64devkit | GPL を含む複数のライセンス | [公式リポジトリ](https://github.com/skeeto/w64devkit) |
| Japanese Language Pack | MIT | [公式リポジトリ](https://github.com/microsoft/vscode-loc) |
| clangd 拡張機能 | MIT | [公式リポジトリ](https://github.com/clangd/vscode-clangd) |
| CodeLLDB 拡張機能 | MIT | [公式リポジトリ](https://github.com/vadimcn/codelldb) |
| clangd・LLDB 本体 | Apache-2.0 WITH LLVM-exception など | [LLVM のライセンス方針](https://llvm.org/docs/DeveloperPolicy.html#copyright-license-and-patents) |

上の表は主なライセンスです。実際の配布物に含まれる個別のライブラリやファイルには、別のライセンスが適用される場合があります。使用するバージョンごとのライセンス文書を確認してください。

### GitHub で共有する場合

本リポジトリの README、スクリプト、設定ファイルのみを公開し、ソフトウェア本体は公式ページからダウンロードする方式を基本とします。GitHub に実行ファイルや拡張機能の本体を含める必要はありません。

### Microsoft Teams で完成済み環境を配布する場合

授業内での配布であっても、各ソフトウェアのライセンス条件を守る必要があります。

- 元の LICENSE、COPYING、NOTICE、著作権表示、第三者ライセンス文書などを削除しないでください。
- 配布する各ソフトウェアの正確なバージョン、入手先、変更内容を記録してください。軽量化スクリプトと変更記録も一緒に共有してください。
- GCC など GPL の対象となる実行ファイルを配布する場合は、対応する完全なソースコード（実際に使用されたバージョンのソースコード、必要なパッチ、ビルド用スクリプトなど）も、適用される GPL の条件に従って提供してください。
- Teams で ZIP を配布する場合は、対応するソースコードを別のアーカイブとして同じ場所に置き、受け取る人が追加料金なしで入手できるようにする方法を推奨します。単にプロジェクトのトップページへのリンクを載せるだけでは十分とは限りません。
- ライセンスで認められた利用、変更、再配布を追加の条件で禁止しないでください。
- 必要なソースコードやライセンス文書を用意できない場合は、完成済み環境の配布は行わず、この作成手順と設定ファイルを共有してください。

参考：[GNU GPL FAQ](https://www.gnu.org/licenses/gpl-faq.html)、[GNU GPL v3](https://www.gnu.org/licenses/gpl-3.0.html)、[GNU GPL v2](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html)

## 7. 授業で配布する前の確認

新しい作業用フォルダで環境を作成し、以下を確認してください。

- [ ] 別の場所に移動してもコンパイルと実行ができる
- [ ] Ctrl + F5 と「実行」メニューの両方で実行できる
- [ ] 日本語の表示と `scanf()` による入力ができる
- [ ] インターネット接続なしで基本的な C プログラムを実行できる
- [ ] 必要な場合、ブレークポイントとステップ実行が使える
- [ ] 個人のファイル、履歴、アカウント情報、認証情報が含まれていない
- [ ] ライセンス文書、バージョン情報、対応するソースコードが用意されている

VSCodium を終了した後、必要に応じて `data/user-data` 内の Cache、Code Cache、GPUCache、CachedExtensionVSIXs、logs などを削除できます。ただし、`User/globalStorage` には clangd 本体が含まれるため、削除しないでください。

完成済み環境を配布する場合は、確認が終わったフォルダ全体を ZIP にまとめます。学生は ZIP を展開し、VSCodium.exe を起動して使用します。

> 注意：本資料のスクリプトと設定例は、軽量化と基本的な C 言語学習を目的としたものです。ソフトウェアのバージョンや学校の PC 環境によって動作が異なる場合があります。配布前に実際の Windows PC で確認してください。
