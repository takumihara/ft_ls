#include "ft_ls.h"

t_entry	*new_entry(void)
{
	t_entry	*entry;

	entry = ft_calloc(1, sizeof(t_entry));
	return (entry);
}

void	free_entry(t_entry *entry)
{
	if (!entry)
		return ;
	if (entry->name)
		free(entry->name);
	if (entry->path)
		free(entry->path);
	if (entry->link_target)
		free(entry->link_target);
	free(entry);
}

void	free_entries(t_entry *entries)
{
	t_entry	*cur;
	t_entry	*next;

	cur = entries;
	while (cur)
	{
		next = cur->next;
		free_entry(cur);
		cur = next;
	}
}

void	add_entry(t_entry **list, t_entry *entry)
{
	t_entry	*cur;

	if (!list || !entry)
		return ;
	if (!*list)
	{
		*list = entry;
		return ;
	}
	cur = *list;
	while (cur->next)
		cur = cur->next;
	cur->next = entry;
}

void	add_entry_sorted(t_entry **list, t_entry *entry,
			int (*cmp)(t_entry *, t_entry *, t_options *), t_options *opts)
{
	t_entry	*cur;
	t_entry	*prev;

	if (!list || !entry)
		return ;
	if (!*list || cmp(entry, *list, opts) < 0)
	{
		entry->next = *list;
		*list = entry;
		return ;
	}
	prev = *list;
	cur = (*list)->next;
	while (cur && cmp(entry, cur, opts) >= 0)
	{
		prev = cur;
		cur = cur->next;
	}
	prev->next = entry;
	entry->next = cur;
}

int	count_entries(t_entry *entries)
{
	int		count;
	t_entry	*cur;

	count = 0;
	cur = entries;
	while (cur)
	{
		count++;
		cur = cur->next;
	}
	return (count);
}
