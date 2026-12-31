# Demonstration documents of spArticle
#
#   make            compile every document with XeLaTeX
#   make <name>     compile a single document, e.g. "make enOnecol"
#   make pdf        compile with pdfLaTeX (English documents only)
#   make clean      remove the auxiliary files

ENGINE  = xelatex
FLAGS   = -interaction=nonstopmode -shell-escape
JOBS    = enOnecol enTwocol cnOnecol cnTwocol
PDFJOBS = enOnecol enTwocol
AUXEXT  = aux bbl bcf blg fdb_latexmk fls idx ilg ind lof log lot nav out \
          run.xml snm synctex.gz thm toc vrb xdv

.PHONY: all pdf clean $(JOBS)

all: $(JOBS)

pdf:
	$(MAKE) ENGINE=pdflatex $(PDFJOBS)

$(JOBS):
	$(ENGINE) $(FLAGS) $@
	biber $@
	$(ENGINE) $(FLAGS) $@
	$(ENGINE) $(FLAGS) $@
	@rm -f $(addprefix $@.,$(AUXEXT))

clean:
	@rm -f $(foreach job,$(JOBS),$(addprefix $(job).,$(AUXEXT)))
