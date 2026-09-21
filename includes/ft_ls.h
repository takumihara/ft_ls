#ifndef FT_LS_H
# define FT_LS_H

# include <stdio.h>
# include <stdlib.h>
# include <unistd.h>
# include <dirent.h>
# include <sys/stat.h>
# include <sys/types.h>
# include <sys/ioctl.h>
# include <sys/xattr.h>
# include <sys/acl.h>
# include <pwd.h>
# include <grp.h>
# include <time.h>
# include <errno.h>
# include <string.h>
# include "libft.h"

/* Exit codes */
# define EXIT_SUCCESS 0
# define EXIT_MINOR 1
# define EXIT_MAJOR 2

/* Time constants */
# define SIX_MONTHS (60 * 60 * 24 * 30 * 6)

/* Color codes */
# define COLOR_RESET "\033[0m"
# define COLOR_BOLD "\033[1m"
# define COLOR_DIR "\033[1;34m"
# define COLOR_LINK "\033[35m"
# define COLOR_EXEC "\033[1;31m"
# define COLOR_BLOCK "\033[34;43m"
# define COLOR_CHAR "\033[34;43m"
# define COLOR_SOCK "\033[32m"
# define COLOR_FIFO "\033[33m"
# define COLOR_SETUID "\033[30;41m"
# define COLOR_SETGID "\033[30;46m"
# define COLOR_STICKY "\033[30;42m"
# define COLOR_STICKY_OW "\033[30;43m"

/*
** Options structure
*/
typedef struct s_options
{
	int		l;
	int		R;
	int		a;
	int		r;
	int		t;
	int		u;
	int		f;
	int		g;
	int		d;
	int		G;
	int		one;
	int		S;
	int		A;
	int		show_total;
	int		show_dir_name;
	int		is_tty;
	int		term_width;
}	t_options;

/*
** File entry structure
*/
typedef struct s_entry
{
	char			*name;
	char			*path;
	struct stat		stat;
	char			*link_target;
	int				has_acl;
	int				has_xattr;
	int				stat_error;
	int				is_link_to_dir;
	struct s_entry	*next;
}	t_entry;

/*
** Directory context for formatting
*/
typedef struct s_dir_context
{
	char		*path;
	t_entry		*entries;
	int			entry_count;
	blkcnt_t	total_blocks;
	int			max_links;
	int			max_owner;
	int			max_group;
	int			max_size;
	int			max_major;
	int			max_minor;
}	t_dir_context;

/*
** Global exit status
*/
extern int	g_exit_status;

/* args/parse_options.c */
int			parse_options(int argc, char **argv, t_options *opts);
void		init_options(t_options *opts);

/* args/parse_targets.c */
t_entry		*parse_targets(int argc, char **argv, int opt_end, t_options *opts);
t_entry		*create_target_entry(char *name);

/* core/process.c */
int			process_targets(t_entry *targets, t_options *opts);
int			process_files(t_entry *files, t_options *opts);
int			process_dirs(t_entry *dirs, t_options *opts, int print_name);

/* core/read_dir.c */
t_entry		*read_directory(char *path, t_options *opts);
t_entry		*create_entry(char *name, char *dir_path);

/* core/stat_entry.c */
int			stat_entry(t_entry *entry, int follow_link);
void		get_link_target(t_entry *entry);
void		get_acl_xattr(t_entry *entry);

/* core/recurse.c */
int			recurse_directories(t_entry *entries, char *base_path,
				t_options *opts);

/* sort/sort.c */
void		sort_entries(t_entry **entries, t_options *opts);
t_entry		*merge_sort(t_entry *list,
				int (*cmp)(t_entry *, t_entry *, t_options *), t_options *opts);

/* sort/compare.c */
int			cmp_name(t_entry *a, t_entry *b, t_options *opts);
int			cmp_time(t_entry *a, t_entry *b, t_options *opts);
int			cmp_size(t_entry *a, t_entry *b, t_options *opts);

/* display/display.c */
void		display_entries(t_entry *entries, t_options *opts);
void		display_dir_header(char *path);
void		display_total(t_entry *entries);

/* display/format_long.c */
void		display_long(t_entry *entries, t_options *opts);
void		calculate_widths(t_entry *entries, t_dir_context *ctx);

/* display/format_simple.c */
void		display_simple(t_entry *entries, t_options *opts);

/* display/format_column.c */
void		display_columns(t_entry *entries, t_options *opts);

/* display/format_perms.c */
void		format_permissions(mode_t mode, char *buf);
char		get_filetype_char(mode_t mode);
char		get_acl_xattr_char(t_entry *entry);

/* display/format_time.c */
void		format_time(time_t file_time, char *buf);

/* display/format_color.c */
char		*get_color(t_entry *entry);
void		print_name_colored(t_entry *entry, t_options *opts);

/* error/error.c */
void		print_error(char *target);
void		print_illegal_option(char c);
void		print_usage(void);

/* utils/entry_utils.c */
t_entry		*new_entry(void);
void		free_entry(t_entry *entry);
void		free_entries(t_entry *entries);
void		add_entry(t_entry **list, t_entry *entry);
void		add_entry_sorted(t_entry **list, t_entry *entry,
				int (*cmp)(t_entry *, t_entry *, t_options *), t_options *opts);
int			count_entries(t_entry *entries);

/* utils/path_utils.c */
char		*join_path(char *dir, char *name);
char		*ft_strdup_safe(const char *s);

/* utils/number_utils.c */
int			num_digits(long long n);
int			ft_max(int a, int b);

/* utils/output.c */
void		ft_putstr(char *s);
void		ft_putchar(char c);
void		ft_putnbr(long long n);
void		ft_putstr_padded(char *s, int width, int left_align);
void		ft_putnbr_padded(long long n, int width);

#endif
