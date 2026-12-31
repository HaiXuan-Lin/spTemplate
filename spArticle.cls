%%
%% File: spArticle.cls
%%
%% Copyright (C) 2025-2026 Haixuan Lin <haixuan.lin2005@gmail.com>
%%
\NeedsTeXFormat{LaTeX2e}[2022-11-01]
\ProvidesExplClass {spArticle} {2026-12-31} {2.0.0}
  {Ready-to-write article class for coursework and notes}


%%% ------------------------------------------------------------------ %%%
%%% Messages
%%% ------------------------------------------------------------------ %%%

\msg_new:nnnn { spArticle } { unknown-choice }
  { Unknown~value~'#2'~for~option~'#1'. }
  { Valid~values~are:~#3. }

\msg_new:nnn { spArticle } { maketitle-ignored }
  { The~title~is~typeset~automatically;~\token_to_str:N \maketitle \ ignored. }


%%% ------------------------------------------------------------------ %%%
%%% Class options
%%% ------------------------------------------------------------------ %%%

\tl_new:N   \l__sparticle_title_tl
\tl_new:N   \l__sparticle_author_tl
\tl_new:N   \g__sparticle_affiliation_tl
\tl_new:N   \l__sparticle_date_tl
\tl_new:N   \g__sparticle_abstract_tl
\str_new:N  \l__sparticle_lang_str
\str_new:N  \l__sparticle_column_str
\str_new:N  \l__sparticle_ref_str
\str_new:N  \l__sparticle_bibstyle_str
\str_new:N  \l__sparticle_mathfont_str
\bool_new:N \l__sparticle_colorlinks_bool
\bool_new:N \l__sparticle_nocite_bool

\DeclareKeys
  {
    % Document metadata
    title       .tl_set:N   = \l__sparticle_title_tl ,
    title       .initial:n  = { Here~is~title } ,
    author      .tl_set:N   = \l__sparticle_author_tl ,
    author      .initial:n  = { author } ,
    affiliation .tl_gset:N  = \g__sparticle_affiliation_tl ,
    affiliation .initial:n  = { affiliation } ,
    date        .tl_set:N   = \l__sparticle_date_tl ,
    date        .initial:n  = { \today } ,
    abstract    .tl_gset:N  = \g__sparticle_abstract_tl ,
    abstract    .initial:n  = { Here~is~abstract } ,
    % Layout
    lang        .choices:nn =
      { en , cn }
      { \str_set_eq:NN \l__sparticle_lang_str \l_keys_choice_str } ,
    lang / unknown   .code:n =
      { \msg_error:nnnnn { spArticle } { unknown-choice } { lang } {#1} { en,~cn } } ,
    lang        .initial:n  = en ,
    column      .choices:nn =
      { onecolumn , twocolumn }
      { \str_set_eq:NN \l__sparticle_column_str \l_keys_choice_str } ,
    column / unknown .code:n =
      {
        \msg_error:nnnnn { spArticle } { unknown-choice }
          { column } {#1} { onecolumn,~twocolumn }
      } ,
    column      .initial:n  = twocolumn ,
    mathfont    .str_set:N  = \l__sparticle_mathfont_str ,
    mathfont    .initial:n  = undefined ,
    colorlinks  .bool_set:N = \l__sparticle_colorlinks_bool ,
    colorlinks  .initial:n  = true ,
    % Bibliography
    ref         .str_set:N  = \l__sparticle_ref_str ,
    ref         .initial:n  = ref ,
    bibstyle    .str_set:N  = \l__sparticle_bibstyle_str ,
    bibstyle    .initial:n  = undefined ,
    nocite      .bool_set:N = \l__sparticle_nocite_bool ,
    nocite      .initial:n  = true ,
  }
\ProcessKeyOptions

\prg_new_conditional:Npnn \__sparticle_if_cn: { T , F , TF }
  {
    \str_if_eq:VnTF \l__sparticle_lang_str { cn }
      { \prg_return_true: } { \prg_return_false: }
  }

\prg_new_conditional:Npnn \__sparticle_if_twocolumn: { T , F , TF }
  {
    \str_if_eq:VnTF \l__sparticle_column_str { twocolumn }
      { \prg_return_true: } { \prg_return_false: }
  }


%%% ------------------------------------------------------------------ %%%
%%% Base class and page layout
%%% ------------------------------------------------------------------ %%%

\__sparticle_if_cn:TF
  { \LoadClass [ \l__sparticle_column_str ] { ctexart } }
  { \LoadClass [ \l__sparticle_column_str ] { article } }

\PassOptionsToPackage
  { a4paper , top = 2.5cm , bottom = 2.5cm , left = 3cm , right = 2.5cm }
  { geometry }
\__sparticle_if_twocolumn:F { \RequirePackage { geometry } }

\RequirePackage { indentfirst }
\pagestyle { plain }

% Only report boxes that are visibly bad.
\int_set:Nn \tex_hbadness:D { 10000 }
\int_set:Nn \tex_vbadness:D { 10000 }
\dim_set:Nn \tex_hfuzz:D { 10pt }
\dim_set:Nn \tex_vfuzz:D { 10pt }


%%% ------------------------------------------------------------------ %%%
%%% Packages
%%% ------------------------------------------------------------------ %%%

% Mathematics, physics and chemistry
\PassOptionsToPackage { version = 4 } { mhchem }
\RequirePackage { mathtools , amsmath , amssymb , amsfonts , mathrsfs }
\RequirePackage { esint , yhmath , cancel , tensor , physics }
\RequirePackage { mhchem , chemfig }

% Colours, graphics and tables
\RequirePackage { xcolor , xkcdcolors , graphicx , pgfplots }
\RequirePackage { tabularx , float , cuted }
\RequirePackage { tikz , tikz-cd , circuitikz }
\RequirePackage { array , pdfpages }

% Text utilities
\RequirePackage { lipsum , fancyvrb }

% TikZ reads its libraries with the current category codes.
\ExplSyntaxOff
\pgfplotsset{compat = 1.18}
\usetikzlibrary{
  arrows, arrows.meta, backgrounds, bending, calc,
  decorations.markings, patterns, shapes, tikzmark
}
\ExplSyntaxOn


%%% ------------------------------------------------------------------ %%%
%%% Fonts
%%% ------------------------------------------------------------------ %%%

% Some font packages insist on defining these commands themselves.
\cs_new_protected:Npn \__sparticle_load_mathfont:nn #1#2
  {
    \clist_map_inline:nn {#1} { \cs_set_eq:NN ##1 \scan_stop: }
    \RequirePackage {#2}
  }

\str_case:VnF \l__sparticle_mathfont_str
  {
    { undefined } { }
    { palatino  }
      { \__sparticle_load_mathfont:nn { \mathscr , \widering } { newpxmath } }
    { fourier   } { \__sparticle_load_mathfont:nn { \widering } { fourier } }
    { fouriernc } { \__sparticle_load_mathfont:nn { \widering } { fouriernc } }
    { times     } { \__sparticle_load_mathfont:nn { \widering } { newtxmath } }
    { newtx     }
      { \__sparticle_load_mathfont:nn { \widering } { newtxmath , newtxtext } }
    { euler     }
      { \__sparticle_load_mathfont:nn { \mathscr , \widering } { eulerpx } }
    { arev      } { \__sparticle_load_mathfont:nn { } { arev } }
    { design    } { \__sparticle_load_mathfont:nn { } { mathdesign } }
    { cmbridge  } { \__sparticle_load_mathfont:nn { } { cmbright } }
    { k         } { \__sparticle_load_mathfont:nn { } { kmath } }
    { ptmx      } { \__sparticle_load_mathfont:nn { } { mathptmx } }
  }
  {
    \msg_error:nneee { spArticle } { unknown-choice }
      { mathfont } { \l__sparticle_mathfont_str }
      {
        palatino,~fourier,~fouriernc,~times,~newtx,~euler,~arev,~
        design,~cmbridge,~k,~ptmx
      }
  }

% Switch to the main (Song) Chinese typeface.
\__sparticle_if_cn:T
  { \NewDocumentCommand \song { } { \CJKfamily { \CJKrmdefault } } }


%%% ------------------------------------------------------------------ %%%
%%% Headings
%%% ------------------------------------------------------------------ %%%

\RequirePackage { titlesec }
\titleformat { \section } [ block ]
  { \centering \bfseries \Large } { \thesection } { 1em } { }


%%% ------------------------------------------------------------------ %%%
%%% Bibliography
%%% ------------------------------------------------------------------ %%%

\str_if_eq:VnT \l__sparticle_bibstyle_str { undefined }
  {
    \str_set:Ne \l__sparticle_bibstyle_str
      { \__sparticle_if_cn:TF { gb7714-2015 } { ieee } }
  }

\RequirePackage { xurl }
\RequirePackage
  [ backend = biber , style = \l__sparticle_bibstyle_str ]
  { biblatex }

% The extension of the database is optional.
\str_if_eq:eeF { \str_range:Nnn \l__sparticle_ref_str { -4 } { -1 } } { .bib }
  { \str_put_right:Nn \l__sparticle_ref_str { .bib } }
\exp_args:NV \addbibresource \l__sparticle_ref_str

\ExplSyntaxOff
\DeclareFieldFormat{url}{\url{#1}}
\DeclareFieldFormat{doi}{%
  \ifhyperref
    {\href{https://doi.org/#1}{DOI: \nolinkurl{#1}}}%
    {DOI: \nolinkurl{#1}}%
}
\ExplSyntaxOn

\hook_gput_code:nnn { enddocument } { . }
  {
    \bool_if:NT \l__sparticle_nocite_bool { \nocite { * } }
    \__sparticle_if_cn:TF
      { \printbibliography [ title = 参考文献 ] }
      { \printbibliography }
  }


%%% ------------------------------------------------------------------ %%%
%%% Hyperlinks and PDF metadata
%%% ------------------------------------------------------------------ %%%

\RequirePackage
  [
    pdfencoding   = auto ,
    psdextra ,
    pdfpagelabels = true ,
    breaklinks    = true ,
    pdfusetitle   = true ,
    pdfkeywords   = { spArticle }
  ]
  { hyperref }

\bool_if:NTF \l__sparticle_colorlinks_bool
  {
    \hypersetup
      {
        colorlinks = true ,
        linkcolor  = blue ,
        citecolor  = blue ,
        urlcolor   = teal ,
        filecolor  = magenta
      }
  }
  { \hypersetup { hidelinks } }


%%% ------------------------------------------------------------------ %%%
%%% Title block
%%% ------------------------------------------------------------------ %%%

% \title, \author and \date are the kernel commands; the class options merely
% provide their initial values.
\exp_args:NV \title  \l__sparticle_title_tl
\exp_args:NV \author \l__sparticle_author_tl
\exp_args:NV \date   \l__sparticle_date_tl

\NewDocumentCommand \affiliation { +m }
  { \tl_gset:Nn \g__sparticle_affiliation_tl {#1} }

% \abstract{<text>} stores the abstract, whereas the standard environment
% \begin{abstract} ... \end{abstract} remains available in the body.
\cs_new_eq:NN \__sparticle_abstract_env: \abstract
\cs_new_protected:Npn \__sparticle_abstract_set:n #1
  { \tl_gset:Nn \g__sparticle_abstract_tl {#1} }
\RenewDocumentCommand \abstract { }
  {
    \str_if_eq:eeTF { \@currenvir } { abstract }
      { \__sparticle_abstract_env: }
      { \__sparticle_abstract_set:n }
  }

\@onlypreamble \title
\@onlypreamble \author
\@onlypreamble \affiliation
\@onlypreamble \date

% Add the typographic details to the data collected by the kernel.
\cs_new_protected:Npn \__sparticle_format_title:
  {
    \tl_gput_left:Nn \@title { \bfseries }
    \tl_if_blank:VF \g__sparticle_affiliation_tl
      {
        \tl_gput_right:Ne \@author
          {
            \exp_not:n { \quad \quad }
            \exp_not:N \textit { \exp_not:V \g__sparticle_affiliation_tl }
          }
      }
  }

\cs_new_protected:Npn \__sparticle_typeset_onecolumn:
  {
    \maketitle
    \tl_if_blank:VF \g__sparticle_abstract_tl
      {
        \begin { abstract }
          \g__sparticle_abstract_tl
        \end { abstract }
        \par
      }
  }

\cs_new_protected:Npn \__sparticle_typeset_twocolumn:
  {
    \begin { strip }
      \vspace { -40pt }
      \@maketitle
      \tl_if_blank:VF \g__sparticle_abstract_tl
        {
          \vspace { 10pt }
          \textbf { \__sparticle_if_cn:TF { 摘要 } { Abstract } } . ~
          \small \g__sparticle_abstract_tl
        }
      \leavevmode
    \end { strip }
  }

\hook_gput_code:nnn { begindocument / end } { . }
  {
    \__sparticle_format_title:
    \__sparticle_if_twocolumn:TF
      { \__sparticle_typeset_twocolumn: }
      { \__sparticle_typeset_onecolumn: }
    \cs_gset_protected:Npn \maketitle
      { \msg_warning:nn { spArticle } { maketitle-ignored } }
  }


%%% ------------------------------------------------------------------ %%%
%%% User commands
%%% ------------------------------------------------------------------ %%%

% \hlmath{<colour>}{<formula>} and \hltext{<colour>}{<text>}
\NewDocumentCommand \hlmath { m m }
  { \colorbox { #1!17 } { $ \displaystyle #2 $ } }
\NewDocumentCommand \hltext { m +m }
  { \colorbox { #1!17 } {#2} }

\endinput
