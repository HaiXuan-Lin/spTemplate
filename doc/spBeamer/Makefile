# Documentation of spBeamer, once per colour style
#
#   make            compile every document with XeLaTeX
#   make <name>     compile a single document, e.g. "make en0"
#   make pdf        compile with pdfLaTeX
#   make clean      remove the auxiliary files

ENGINE  = xelatex
FLAGS   = -interaction=nonstopmode -shell-escape
JOBS    = en0 en1 en2 en3 en4 en5
PDFJOBS = $(JOBS)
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
