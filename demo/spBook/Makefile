# Demonstration book of spBook (Chinese, hence XeLaTeX only)
#
#   make            compile every document with XeLaTeX
#   make <name>     compile a single document, e.g. "make demo"
#   make clean      remove the auxiliary files

ENGINE  = xelatex
FLAGS   = -interaction=nonstopmode -shell-escape
JOBS    = demo
AUXEXT  = aux bbl bcf blg fdb_latexmk fls idx ilg ind lof log lot nav out \
          run.xml snm synctex.gz thm toc vrb xdv

.PHONY: all clean $(JOBS)

all: $(JOBS)

$(JOBS):
	$(ENGINE) $(FLAGS) $@
	biber $@
	$(ENGINE) $(FLAGS) $@
	$(ENGINE) $(FLAGS) $@
	@rm -f $(addprefix $@.,$(AUXEXT)) statement.idx statement.ind statement.ilg

clean:
	@rm -f $(foreach job,$(JOBS),$(addprefix $(job).,$(AUXEXT))) statement.idx statement.ind statement.ilg
