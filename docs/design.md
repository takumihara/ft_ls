# ft_ls 設計書

## 概要

UNIXの`ls`コマンドを再実装する。必須オプション（-l, -R, -a, -r, -t）とボーナス機能を含む完全な設計。

---

## 1. プログラム全体の流れ

```
main()
    ├── parse_arguments()      # 引数解析（オプション + ターゲット）
    ├── validate_targets()     # ターゲットの存在確認・エラー出力
    ├── sort_targets()         # ターゲット自体をソート
    ├── process_files()        # ファイル引数を先に処理
    ├── process_directories()  # ディレクトリ引数を処理
    │       └── list_directory()
    │               ├── read_entries()
    │               ├── sort_entries()
    │               ├── print_entries()
    │               └── recurse_subdirs()  # -R の場合
    └── cleanup()              # メモリ解放
```

---

## 2. データ構造

### 2.1 オプション管理

```c
typedef struct s_options
{
    // 必須オプション
    int     l;          // 詳細表示
    int     R;          // 再帰
    int     a;          // 隠しファイル表示
    int     r;          // 逆順ソート
    int     t;          // 更新時刻順ソート

    // ボーナスオプション
    int     u;          // アクセス時刻を使用（-tと併用で atime ソート、-lと併用で atime 表示）
    int     f;          // ソートしない（-aを暗黙的に有効化）
    int     g;          // -l と同様だが所有者を表示しない
    int     d;          // ディレクトリ自体を表示（中身を表示しない）
    int     G;          // カラー表示
    int     one;        // 1ファイル1行（-1）
    int     S;          // サイズ順ソート
    int     A;          // . と .. 以外の隠しファイル表示

    // 表示制御
    int     show_total;     // total 行を表示するか
    int     show_dir_name;  // ディレクトリ名ヘッダーを表示するか
    int     is_tty;         // 出力先がターミナルか
    int     term_width;     // ターミナル幅（カラム表示用）
}   t_options;
```

### 2.2 ファイルエントリ

```c
typedef struct s_entry
{
    char            *name;          // ファイル名
    char            *path;          // フルパス
    struct stat     stat;           // ファイル情報
    char            *link_target;   // シンボリックリンク先（リンクの場合）

    // ACL/拡張属性（ボーナス）
    int             has_acl;        // ACLがあるか
    int             has_xattr;      // 拡張属性があるか

    struct s_entry  *next;          // リンクリスト用
}   t_entry;
```

### 2.3 ディレクトリコンテキスト

```c
typedef struct s_dir_context
{
    char        *path;              // ディレクトリパス
    t_entry     *entries;           // エントリリスト
    int         entry_count;        // エントリ数
    blkcnt_t    total_blocks;       // total 表示用

    // カラム幅計算用（-l 表示）
    int         max_links;          // リンク数の最大桁数
    int         max_owner;          // 所有者名の最大幅
    int         max_group;          // グループ名の最大幅
    off_t       max_size;           // サイズの最大桁数
    int         max_major;          // メジャー番号の最大桁数（デバイスファイル用）
    int         max_minor;          // マイナー番号の最大桁数
}   t_dir_context;
```

---

## 3. モジュール構成

```
ft_ls/
├── Makefile
├── includes/
│   ├── ft_ls.h             # メインヘッダー
│   ├── options.h           # オプション関連
│   ├── entry.h             # エントリ構造体
│   └── display.h           # 表示関連
├── libft/
│   └── ...
└── srcs/
    ├── main.c              # エントリポイント
    ├── args/
    │   ├── parse_options.c     # オプション解析
    │   └── parse_targets.c     # ターゲット解析
    ├── core/
    │   ├── process.c           # メイン処理ループ
    │   ├── read_dir.c          # ディレクトリ読み込み
    │   ├── stat_entry.c        # stat情報取得
    │   └── recurse.c           # 再帰処理
    ├── sort/
    │   ├── sort.c              # ソートエントリポイント
    │   ├── cmp_name.c          # 名前比較
    │   ├── cmp_time.c          # 時刻比較
    │   └── cmp_size.c          # サイズ比較（ボーナス）
    ├── display/
    │   ├── display.c           # 表示エントリポイント
    │   ├── format_long.c       # -l 形式
    │   ├── format_simple.c     # 単純形式（1行1ファイル）
    │   ├── format_column.c     # カラム形式（ボーナス）
    │   ├── format_perms.c      # パーミッション文字列
    │   ├── format_time.c       # 時刻フォーマット
    │   └── format_color.c      # カラー表示（ボーナス）
    ├── acl/                     # ボーナス
    │   ├── acl.c               # ACL取得
    │   └── xattr.c             # 拡張属性取得
    ├── error/
    │   ├── error.c             # エラー出力
    │   └── error_msg.c         # エラーメッセージ生成
    └── utils/
        ├── entry_utils.c       # エントリ操作
        ├── path_utils.c        # パス操作
        └── memory.c            # メモリ管理
```

---

## 4. 処理フロー詳細

### 4.1 引数解析 (parse_arguments)

```
入力: argc, argv
出力: t_options, char **targets

1. argv[1] から順に解析
2. '-' で始まる場合:
   - '--' なら以降はすべてターゲット
   - 各文字をオプションとして解析
   - 不正オプションはエラー出力して終了
3. '-' で始まらない場合:
   - ターゲットリストに追加
4. ターゲットがない場合は "." を追加
```

### 4.2 ターゲット処理 (process_targets)

```
1. 各ターゲットに lstat() を実行
2. エラーのあるターゲット:
   - エラーメッセージを出力（アルファベット順）
   - リストから除外
3. 残りを種類で分類:
   - ファイル（シンボリックリンク含む）
   - ディレクトリ
4. それぞれをソート

処理順序:
1. ファイルを表示（-l or 単純形式）
2. ディレクトリを順に処理
   - 複数ターゲットまたはファイルがあった場合はヘッダー表示
```

### 4.3 ディレクトリ処理 (list_directory)

```
入力: path, t_options
出力: なし（標準出力へ）

1. opendir(path)
2. readdir() でエントリを読み込み
   - -a がなければ '.' で始まるものをスキップ
   - -A なら '.' と '..' のみスキップ
   - 各エントリに stat()/lstat() を実行
3. closedir()
4. エントリをソート
5. エントリを表示
6. -R の場合:
   - ディレクトリエントリを抽出
   - 各サブディレクトリに対して再帰呼び出し
7. メモリ解放
```

### 4.4 ソート (sort_entries)

```
ソート優先度:
1. -f: ソートしない（読み込み順）
2. -t: 時刻順（-u があれば atime、なければ mtime）
3. -S: サイズ順（ボーナス）
4. デフォルト: 名前のアルファベット順（ASCII順）

-r がある場合は最終結果を逆順にする

アルゴリズム: マージソート（安定ソート）
※リンクリストに適しており、O(n log n) を保証
```

### 4.5 表示 (display_entries)

```
表示形式の決定:
1. -l または -g: 詳細形式
2. -1 または 出力先がパイプ: 1行1ファイル
3. -f: 1行1ファイル（暗黙的）
4. それ以外（ボーナス）: カラム形式

詳細形式 (-l) の各行:
[ファイルタイプ][パーミッション][ACL/xattr] [リンク数] [所有者] [グループ] [サイズ] [時刻] [名前]

例:
-rw-r--r--@  1 user  staff   1234 Dec 25 12:34 file.txt
drwxr-xr-x   5 user  staff    160 Dec 25 12:34 directory
lrwxr-xr-x   1 user  staff     10 Dec 25 12:34 link -> target
```

---

## 5. オプション別の影響

| オプション | 読込 | ソート | 表示 | 再帰 |
|-----------|------|--------|------|------|
| -l | - | - | 詳細形式 | - |
| -R | - | - | ヘッダー追加 | 有効 |
| -a | 隠しファイル含む | - | - | - |
| -r | - | 逆順 | - | - |
| -t | - | mtime順 | - | - |
| -u | - | atime順(-t時) | atime表示(-l時) | - |
| -f | 隠しファイル含む | 無効 | - | - |
| -g | - | - | 所有者非表示 | - |
| -d | ディレクトリ自体 | - | - | 無効 |
| -G | - | - | カラー | - |
| -S | - | サイズ順 | - | - |
| -1 | - | - | 1行1ファイル | - |
| -A | .と..以外の隠し | - | - | - |

---

## 6. -l 表示のフォーマット詳細

### 6.1 ファイルタイプ文字

| 文字 | 種類 |
|------|------|
| `-` | 通常ファイル |
| `d` | ディレクトリ |
| `l` | シンボリックリンク |
| `c` | キャラクタデバイス |
| `b` | ブロックデバイス |
| `p` | FIFO (名前付きパイプ) |
| `s` | ソケット |

### 6.2 パーミッション文字

```
位置: rwxrwxrwx (owner/group/other)

特殊ビット:
- setuid (owner x): 's' (実行可能) / 'S' (実行不可)
- setgid (group x): 's' (実行可能) / 'S' (実行不可)
- sticky (other x): 't' (実行可能) / 'T' (実行不可)
```

### 6.3 ACL/拡張属性インジケータ（ボーナス）

```
パーミッションの後に1文字:
- '@': 拡張属性あり
- '+': ACLあり
- ' ': なし

優先度: '@' > '+'
```

### 6.4 時刻フォーマット

```
6ヶ月以内: "Mon DD HH:MM"  例: "Dec 25 12:34"
6ヶ月超:   "Mon DD  YYYY"  例: "Jun 15  2023"

※ ctime() の出力から切り出す
```

### 6.5 カラム幅

```c
// 各フィールドは右寄せ（名前は左寄せ）
// 幅はディレクトリ内の最大値に合わせる

printf("%s%s %*d %-*s  %-*s  %*lld %s %s\n",
    perms,              // 10文字固定
    acl_char,           // 1文字
    link_width, links,  // リンク数
    owner_width, owner, // 所有者
    group_width, group, // グループ
    size_width, size,   // サイズ
    time_str,           // 12文字固定
    name                // 名前
);
```

---

## 7. カラー表示（ボーナス）

### 7.1 ファイル種類別の色

```c
typedef struct s_colors
{
    char *dir;          // ディレクトリ: 青太字
    char *link;         // シンボリックリンク: マゼンタ
    char *exec;         // 実行可能: 赤太字
    char *block;        // ブロックデバイス: 青(黄背景)
    char *char_dev;     // キャラクタデバイス: 青(黄背景)
    char *socket;       // ソケット: 緑
    char *pipe;         // FIFO: 黄
    char *setuid;       // setuid: 黒(赤背景)
    char *setgid;       // setgid: 黒(シアン背景)
    char *sticky;       // sticky: 黒(緑背景)
    char *reset;        // リセット: "\033[0m"
}   t_colors;
```

### 7.2 ANSIエスケープシーケンス

```c
#define COLOR_RESET     "\033[0m"
#define COLOR_BOLD      "\033[1m"
#define COLOR_RED       "\033[31m"
#define COLOR_GREEN     "\033[32m"
#define COLOR_YELLOW    "\033[33m"
#define COLOR_BLUE      "\033[34m"
#define COLOR_MAGENTA   "\033[35m"
#define COLOR_CYAN      "\033[36m"
#define COLOR_BG_YELLOW "\033[43m"
// ...
```

---

## 8. カラム表示（ボーナス）

### 8.1 アルゴリズム

```
1. ターミナル幅を取得 (ioctl + TIOCGWINSZ)
2. 最長ファイル名の長さを取得
3. カラム数を計算: width / (max_name + padding)
4. 行数を計算: (count + columns - 1) / columns
5. 縦方向に並べて出力

例 (4カラム、6ファイル):
file1   file3   file5
file2   file4   file6
```

### 8.2 実装

```c
void display_columns(t_entry *entries, t_options *opts)
{
    int     count = count_entries(entries);
    int     max_len = get_max_name_len(entries);
    int     col_width = max_len + 2;  // padding
    int     cols = opts->term_width / col_width;
    int     rows;

    if (cols == 0)
        cols = 1;
    rows = (count + cols - 1) / cols;

    // エントリを配列に変換（インデックスアクセス用）
    t_entry **arr = entries_to_array(entries);

    for (int row = 0; row < rows; row++)
    {
        for (int col = 0; col < cols; col++)
        {
            int idx = col * rows + row;
            if (idx < count)
                print_with_padding(arr[idx]->name, col_width);
        }
        write(1, "\n", 1);
    }
}
```

---

## 9. エラー処理

### 9.1 エラーの種類

| 状況 | 動作 |
|------|------|
| 不正オプション | エラー出力 → 即終了(exit 2) |
| 存在しないファイル | エラー出力 → 続行 |
| 権限なし | エラー出力 → 続行 |
| malloc失敗 | エラー出力 → 即終了(exit 1) |

### 9.2 エラーメッセージ形式

```
ft_ls: <filename>: <strerror(errno)>

例:
ft_ls: nonexistent: No such file or directory
ft_ls: noperm: Permission denied
```

### 9.3 終了コード

```c
#define EXIT_SUCCESS    0   // 正常終了
#define EXIT_FAILURE    1   // 軽微なエラー（ファイルアクセス不可等）
#define EXIT_ERROR      2   // 重大なエラー（不正オプション等）
```

---

## 10. 主要関数プロトタイプ

```c
// main.c
int         main(int argc, char **argv);

// args/parse_options.c
int         parse_options(int argc, char **argv, t_options *opts);
void        init_options(t_options *opts);

// args/parse_targets.c
char        **parse_targets(int argc, char **argv, int opt_end);

// core/process.c
int         process_targets(char **targets, t_options *opts);
int         process_files(t_entry *files, t_options *opts);
int         process_dirs(t_entry *dirs, t_options *opts);

// core/read_dir.c
t_entry     *read_directory(char *path, t_options *opts);
t_entry     *create_entry(char *name, char *dir_path);

// core/stat_entry.c
int         stat_entry(t_entry *entry, int follow_link);
void        get_link_target(t_entry *entry);

// core/recurse.c
int         recurse_directories(t_entry *entries, t_options *opts);

// sort/sort.c
void        sort_entries(t_entry **entries, t_options *opts);
t_entry     *merge_sort(t_entry *list, int (*cmp)(t_entry*, t_entry*, t_options*), t_options *opts);

// sort/cmp_*.c
int         cmp_name(t_entry *a, t_entry *b, t_options *opts);
int         cmp_time(t_entry *a, t_entry *b, t_options *opts);
int         cmp_size(t_entry *a, t_entry *b, t_options *opts);

// display/display.c
void        display_entries(t_entry *entries, t_dir_context *ctx, t_options *opts);
void        calculate_widths(t_entry *entries, t_dir_context *ctx);

// display/format_long.c
void        display_long(t_entry *entries, t_dir_context *ctx, t_options *opts);
void        print_entry_long(t_entry *entry, t_dir_context *ctx, t_options *opts);

// display/format_perms.c
void        format_permissions(mode_t mode, char *buf);
char        get_filetype_char(mode_t mode);

// display/format_time.c
void        format_time(time_t mtime, char *buf);

// display/format_color.c (ボーナス)
char        *get_color(t_entry *entry, t_options *opts);
void        print_colored_name(t_entry *entry, t_options *opts);

// display/format_column.c (ボーナス)
void        display_columns(t_entry *entries, t_options *opts);

// acl/acl.c (ボーナス)
int         has_acl(char *path);

// acl/xattr.c (ボーナス)
int         has_xattr(char *path);

// error/error.c
void        print_error(char *target);
void        print_error_msg(char *msg);
int         set_exit_status(int status);

// utils/entry_utils.c
t_entry     *new_entry(void);
void        free_entry(t_entry *entry);
void        free_entries(t_entry *entries);
void        add_entry(t_entry **list, t_entry *entry);
int         count_entries(t_entry *entries);

// utils/path_utils.c
char        *join_path(char *dir, char *name);
char        *get_basename(char *path);
```

---

## 11. Makefile

```makefile
NAME        = ft_ls

CC          = cc
CFLAGS      = -Wall -Wextra -Werror

SRCDIR      = srcs
INCDIR      = includes
LIBFTDIR    = libft
OBJDIR      = objs

SRCS        = $(shell find $(SRCDIR) -name '*.c')
OBJS        = $(SRCS:$(SRCDIR)/%.c=$(OBJDIR)/%.o)
LIBFT       = $(LIBFTDIR)/libft.a

all: $(NAME)

$(NAME): $(LIBFT) $(OBJS)
	$(CC) $(CFLAGS) $(OBJS) -L$(LIBFTDIR) -lft -o $(NAME)

$(LIBFT):
	$(MAKE) -C $(LIBFTDIR)

$(OBJDIR)/%.o: $(SRCDIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I$(INCDIR) -I$(LIBFTDIR) -c $< -o $@

clean:
	$(MAKE) -C $(LIBFTDIR) clean
	rm -rf $(OBJDIR)

fclean: clean
	$(MAKE) -C $(LIBFTDIR) fclean
	rm -f $(NAME)

re: fclean all

.PHONY: all clean fclean re
```

---

## 12. テスト計画

### 12.1 基本テスト

```bash
# オプションなし
./ft_ls
./ft_ls .
./ft_ls /tmp

# 各オプション単体
./ft_ls -l
./ft_ls -a
./ft_ls -R
./ft_ls -r
./ft_ls -t

# オプション組み合わせ
./ft_ls -la
./ft_ls -lRa
./ft_ls -lrt
./ft_ls -laRrt
```

### 12.2 エッジケース

```bash
# 存在しないファイル
./ft_ls nonexistent

# 権限なし
./ft_ls /root

# 混合引数
./ft_ls file1 dir1 nonexistent file2 dir2

# 特殊ファイル
./ft_ls -l /dev/null /dev/zero

# シンボリックリンク
./ft_ls -l link_to_file link_to_dir

# 隠しファイルのみのディレクトリ
./ft_ls -a hidden_only_dir
```

### 12.3 比較テスト

```bash
# システムの ls と出力を比較
diff <(ls -l) <(./ft_ls -l)
diff <(ls -la) <(./ft_ls -la)
diff <(ls -lR /tmp) <(./ft_ls -lR /tmp)
```

---

## 13. 実装順序の推奨

1. **Phase 1: 基盤**
   - 引数解析（オプション + ターゲット）
   - 基本的なディレクトリ読み込み
   - 単純表示（ファイル名のみ）

2. **Phase 2: 必須オプション**
   - `-a` (隠しファイル)
   - ソート機能（名前順）
   - `-r` (逆順)
   - `-t` (時刻順)
   - `-R` (再帰) ← 早めに実装

3. **Phase 3: -l 表示**
   - stat情報の取得
   - パーミッション文字列
   - 所有者/グループ名
   - 時刻フォーマット
   - カラム幅調整

4. **Phase 4: エラー処理**
   - 存在しないファイル
   - 権限エラー
   - メモリエラー

5. **Phase 5: ボーナス**
   - ACL/拡張属性
   - カラム表示
   - カラー表示
   - 追加オプション

---

## 14. 注意事項

### 14.1 stat vs lstat

- `stat()`: シンボリックリンクを追跡してリンク先の情報を取得
- `lstat()`: シンボリックリンク自体の情報を取得

→ **基本的に `lstat()` を使用**（`ls` のデフォルト動作）

### 14.2 シンボリックリンクの表示

```
-l 表示時:
link_name -> target_path

引数に直接指定された場合 vs ディレクトリ内で発見された場合で挙動が異なる
```

### 14.3 total 行

```
-l 表示時、ディレクトリの先頭に表示:
total <512バイトブロック数の合計>

※ macOS と Linux で計算方法が異なる場合あり
```

### 14.4 デバイスファイル

```
サイズの代わりにメジャー/マイナー番号を表示:
crw-rw-rw-  1 root  wheel    3,   2 Dec 25 12:34 /dev/null
             major ↑    ↑ minor
```
