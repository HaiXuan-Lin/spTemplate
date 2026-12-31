![Cover](pic/cover.png)

# spTemplate

Three LaTeX classes that keep your `.tex` file short, so that you can concentrate on the text instead of the preamble.

> [!NOTE]
> The templates are made for students who are new to LaTeX but need it for their writing tasks. They are **not** intended for submissions to journals or conferences.

## Example

```latex
\documentclass[
  lang   = cn,
  column = twocolumn,
  ref    = refcn
]{spArticle}

\title{用单摆测量重力加速度}
\author{香饽饽}
\affiliation{复旦大学}
\abstract{本实验通过测量单摆的周期确定重力加速度……}

\begin{document}
  \section{引言}
    单摆是物理学中最古老的精密仪器之一……
\end{document}
```

The complete source is [cnTwocol.tex](demo/spArticle/cnTwocol.tex); the result looks like this:

![A Chinese article in two columns](pic/cn2col.png)

## Getting started

1. Clone or download the repository.

   ```sh
   git clone https://github.com/HaiXuan-Lin/spTemplate.git
   ```

2. Copy the class file that you need, for example `spArticle.cls`, into the folder of your document. Each class is a single, self-contained file.

3. Create a `.tex` file as shown above and, if you cite something, a `.bib` file. By default the classes look for `ref.bib`; another name is given with the option `ref`.

4. Compile the document with XeLaTeX and biber:

   ```sh
   xelatex -shell-escape <file>
   biber <file>
   xelatex -shell-escape <file>
   xelatex -shell-escape <file>
   ```

   `-shell-escape` is needed by `spBook` to sort its statement index. English documents can be compiled with pdfLaTeX, too; use XeLaTeX for Chinese.

The classes require LaTeX 2022-11-01 or newer, that is, TeX Live 2023 or a current MiKTeX.

## Commands

| Command | `spArticle` | `spBeamer` | `spBook` |
| --- | :---: | :---: | :---: |
| `\title{…}`, `\author{…}`, `\date{…}` | ✓ | ✓ | ✓ |
| `\subtitle{…}` | | ✓ | |
| `\affiliation{…}` | ✓ | ✓ | |
| `\abstract{…}` | ✓ | | |
| `\coverpage{…}` | | | ✓ |
| `\chapter[short title]{title}` | | | ✓ |

In `spBeamer`, `\author` and `\affiliation` accept a short form for the footline, e.g.
`\author[SP]{Sweet Pastry}`.

## Options

| Option | Values (default first) | Classes |
| --- | --- | --- |
| `lang` | `en`, `cn` | all |
| `ref` | name of the `.bib` file (`ref`) | all |
| `bibstyle` | any biblatex style (`ieee` or `gb7714-2015`, depending on `lang`) | all |
| `nocite` | `true`, `false`: also print entries that are not cited | all |
| `colorlinks` | `true`, `false` | all |
| `mathfont` | `palatino`, `fourier`, `times`, `euler`, … | all |
| `column` | `twocolumn`, `onecolumn` | `spArticle` |
| `refsegment` | `false`, `true`: print short references on the slides that cite them instead of a list at the end | `spBeamer` |
| `style` | `0` to `5` | `spBeamer` |
| `sectionpagestyle` | `0`, `1` | `spBeamer` |
| `geometry` | `a4`, `b5` | `spBook` |
| `margin` | `false`, `true`: wide margin for notes | `spBook` |
| `colorbox` | `false`, `true`: coloured theorems | `spBook` |
| `coverpage` | a `.pdf` or `.tex` file | `spBook` |

The metadata (`title`, `author`, …) can be given as options, too.

## Gallery

### spArticle

![Documentation of spArticle, pages 1 and 2](pic/spArticleDemo1.png)
![Documentation of spArticle, pages 3 and 4](pic/spArticleDemo2.png)

### spBeamer

![The six colour styles](pic/spBeamerDemo1.png)
![Slides of the light demo](pic/spBeamerDemo2.png)
![Slides of the dark demo](pic/spBeamerDemo3.png)
![Blocks and highlighting](pic/spBeamerDemo4.png)
![Mathematics, diagrams and chemistry](pic/spBeamerDemo5.png)

### spBook

![Cover and title page](pic/spBookDemo1.png)
![Table of contents and preface](pic/spBookDemo2.png)
![Coloured statements and diagrams](pic/spBookDemo3.png)
![A chapter of a Chinese novel](pic/spBookDemo4.png)
![Mathematics in Chinese with notes in the margin](pic/spBookDemo5.png)

## Building the demos

Every folder in `demo` and `doc` contains a `Makefile`:

```sh
cd demo/spArticle
make              # all documents
make cnTwocol     # a single document
```

## Feedback

If you encounter an error or a warning, please open an [issue](https://github.com/HaiXuan-Lin/spTemplate/issues).

## License

[CC BY 4.0](LICENSE)
