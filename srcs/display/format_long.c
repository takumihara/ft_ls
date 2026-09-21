#include "ft_ls.h"

void	calculate_widths(t_entry *entries, t_dir_context *ctx)
{
	t_entry			*cur;
	struct passwd	*pw;
	struct group	*gr;
	int				len;

	ctx->max_links = 0;
	ctx->max_owner = 0;
	ctx->max_group = 0;
	ctx->max_size = 0;
	cur = entries;
	while (cur)
	{
		if (!cur->stat_error)
		{
			ctx->max_links = ft_max(ctx->max_links,
					num_digits(cur->stat.st_nlink));
			pw = getpwuid(cur->stat.st_uid);
			if (pw)
				len = ft_strlen(pw->pw_name);
			else
				len = num_digits(cur->stat.st_uid);
			ctx->max_owner = ft_max(ctx->max_owner, len);
			gr = getgrgid(cur->stat.st_gid);
			if (gr)
				len = ft_strlen(gr->gr_name);
			else
				len = num_digits(cur->stat.st_gid);
			ctx->max_group = ft_max(ctx->max_group, len);
			ctx->max_size = ft_max(ctx->max_size,
					num_digits(cur->stat.st_size));
		}
		cur = cur->next;
	}
}

static void	print_owner_group(t_entry *entry, t_dir_context *ctx,
				t_options *opts)
{
	struct passwd	*pw;
	struct group	*gr;

	if (!opts->g)
	{
		pw = getpwuid(entry->stat.st_uid);
		if (pw)
			ft_putstr_padded(pw->pw_name, ctx->max_owner, 1);
		else
			ft_putnbr_padded(entry->stat.st_uid, ctx->max_owner);
		ft_putstr("  ");
	}
	gr = getgrgid(entry->stat.st_gid);
	if (gr)
		ft_putstr_padded(gr->gr_name, ctx->max_group, 1);
	else
		ft_putnbr_padded(entry->stat.st_gid, ctx->max_group);
}

static void	print_entry_long(t_entry *entry, t_dir_context *ctx,
				t_options *opts)
{
	char	perms[12];
	char	time_buf[20];
	time_t	file_time;

	format_permissions(entry->stat.st_mode, perms);
	ft_putstr(perms);
	ft_putchar(get_acl_xattr_char(entry));
	ft_putchar(' ');
	ft_putnbr_padded(entry->stat.st_nlink, ctx->max_links);
	ft_putchar(' ');
	print_owner_group(entry, ctx, opts);
	ft_putstr("  ");
	ft_putnbr_padded(entry->stat.st_size, ctx->max_size);
	ft_putchar(' ');
	if (opts->u)
		file_time = entry->stat.st_atime;
	else
		file_time = entry->stat.st_mtime;
	format_time(file_time, time_buf);
	ft_putstr(time_buf);
	ft_putchar(' ');
	print_name_colored(entry, opts);
	if (S_ISLNK(entry->stat.st_mode) && entry->link_target)
	{
		ft_putstr(" -> ");
		ft_putstr(entry->link_target);
	}
	ft_putchar('\n');
}

void	display_long(t_entry *entries, t_options *opts)
{
	t_dir_context	ctx;
	t_entry			*cur;

	calculate_widths(entries, &ctx);
	cur = entries;
	while (cur)
	{
		if (!cur->stat_error)
			print_entry_long(cur, &ctx, opts);
		cur = cur->next;
	}
}
