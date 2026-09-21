#include "ft_ls.h"

int	stat_entry(t_entry *entry, int follow_link)
{
	if (follow_link)
		return (stat(entry->path, &entry->stat));
	return (lstat(entry->path, &entry->stat));
}

void	get_link_target(t_entry *entry)
{
	char	buf[1024];
	ssize_t	len;

	len = readlink(entry->path, buf, sizeof(buf) - 1);
	if (len < 0)
	{
		entry->link_target = NULL;
		return ;
	}
	buf[len] = '\0';
	entry->link_target = ft_strdup(buf);
}

void	get_acl_xattr(t_entry *entry)
{
	ssize_t	xattr_size;
	acl_t	acl;

	entry->has_xattr = 0;
	entry->has_acl = 0;
	xattr_size = listxattr(entry->path, NULL, 0, XATTR_NOFOLLOW);
	if (xattr_size > 0)
		entry->has_xattr = 1;
	acl = acl_get_link_np(entry->path, ACL_TYPE_EXTENDED);
	if (acl)
	{
		entry->has_acl = 1;
		acl_free(acl);
	}
}
