#include "ft_ls.h"

char	get_filetype_char(mode_t mode)
{
	if (S_ISREG(mode))
		return ('-');
	if (S_ISDIR(mode))
		return ('d');
	if (S_ISLNK(mode))
		return ('l');
	if (S_ISCHR(mode))
		return ('c');
	if (S_ISBLK(mode))
		return ('b');
	if (S_ISFIFO(mode))
		return ('p');
	if (S_ISSOCK(mode))
		return ('s');
	return ('?');
}

static void	format_special_bits(mode_t mode, char *buf)
{
	if (mode & S_ISUID)
	{
		if (buf[3] == 'x')
			buf[3] = 's';
		else
			buf[3] = 'S';
	}
	if (mode & S_ISGID)
	{
		if (buf[6] == 'x')
			buf[6] = 's';
		else
			buf[6] = 'S';
	}
	if (mode & S_ISVTX)
	{
		if (buf[9] == 'x')
			buf[9] = 't';
		else
			buf[9] = 'T';
	}
}

void	format_permissions(mode_t mode, char *buf)
{
	buf[0] = get_filetype_char(mode);
	buf[1] = (mode & S_IRUSR) ? 'r' : '-';
	buf[2] = (mode & S_IWUSR) ? 'w' : '-';
	buf[3] = (mode & S_IXUSR) ? 'x' : '-';
	buf[4] = (mode & S_IRGRP) ? 'r' : '-';
	buf[5] = (mode & S_IWGRP) ? 'w' : '-';
	buf[6] = (mode & S_IXGRP) ? 'x' : '-';
	buf[7] = (mode & S_IROTH) ? 'r' : '-';
	buf[8] = (mode & S_IWOTH) ? 'w' : '-';
	buf[9] = (mode & S_IXOTH) ? 'x' : '-';
	buf[10] = '\0';
	format_special_bits(mode, buf);
}

char	get_acl_xattr_char(t_entry *entry)
{
	if (entry->has_xattr)
		return ('@');
	if (entry->has_acl)
		return ('+');
	return (' ');
}
