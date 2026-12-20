\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{InfoSecBook}[2026/12/20 v1.0 Book class for the Information Security notes]

% Pass any options on to the book class, then load it with the house defaults.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
\ProcessOptions\relax

\LoadClass[a4paper,12pt]{book}

% The shared style file (packages, environments, commands).
\RequirePackage{InfoSec}

% Standard front matter: title page and table of contents.
\newcommand{\bookfrontmatter}{%
    \maketitle
    \tableofcontents\label{toc}%
}

\endinput
