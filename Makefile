# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: takumi                                      +#+  +:+       +#+        #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2025/01/01 00:00:00 by takumi            #+#    #+#              #
#    Updated: 2025/01/01 00:00:00 by takumi           ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

NAME = ft_ls

CC = cc
CFLAGS = -Wall -Wextra -Werror

SRCDIR = srcs
INCDIR = includes
LIBFTDIR = libft
OBJDIR = objs

SRCS = $(SRCDIR)/main.c \
       $(SRCDIR)/args/parse_options.c \
       $(SRCDIR)/args/parse_targets.c \
       $(SRCDIR)/core/process.c \
       $(SRCDIR)/core/read_dir.c \
       $(SRCDIR)/core/stat_entry.c \
       $(SRCDIR)/core/recurse.c \
       $(SRCDIR)/sort/sort.c \
       $(SRCDIR)/sort/compare.c \
       $(SRCDIR)/display/display.c \
       $(SRCDIR)/display/format_long.c \
       $(SRCDIR)/display/format_simple.c \
       $(SRCDIR)/display/format_column.c \
       $(SRCDIR)/display/format_perms.c \
       $(SRCDIR)/display/format_time.c \
       $(SRCDIR)/display/format_color.c \
       $(SRCDIR)/error/error.c \
       $(SRCDIR)/utils/entry_utils.c \
       $(SRCDIR)/utils/path_utils.c \
       $(SRCDIR)/utils/number_utils.c \
       $(SRCDIR)/utils/output.c

OBJS = $(SRCS:$(SRCDIR)/%.c=$(OBJDIR)/%.o)
LIBFT = $(LIBFTDIR)/libft.a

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
