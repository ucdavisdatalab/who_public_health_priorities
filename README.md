# Uncovering Shifts in Public Health Priorities at the World Health Organization during the COVID-19 Pandemic

[top]: #uncovering-public-health-priorities-at-the-world-health-organization

<!-- TODO: Eventually, add DOI -->
This repository contains code and technical documentation for the paper
_Uncovering Shifts in Public Health Priorities at the World Health Organization
during the COVID-19 Pandemic_.

Abstract:

With thousands of diplomatic statements on diverse topics, the systematic
analysis of WHA meetings has remained a challenge, leaving researchers without
a clear historical record of country positions on public health issues. We
analyze the deliberations of World Health Assembly proceedings from 2016-2023.
We use natural language processing to quantify the emphasis on seven different
key topic areas and show the usefulness of these classifications in
understanding governance by analyzing one of the most prominent, infectious
disease. Trained BERT-based models perform with precision compared to more
computationally-intensive chat-based models in our setting, and allow greater
interpretability by allowing identification of exactly which words and phrases
it uses to determine the topic areas of passages from WHA meeting summaries.
The results uncover a growing emphasis on _universal access to healthcare_
(especially through primary care) over the period. During the pandemic itself,
we document the shift in debate toward concerns around whether intellectual
property rights should be fully applied during a public health emergency and
the degree to which existing flexibilities within the World Trade Organization
Agreement on Trade-Related Aspects of Intellectual Property Rights are
sufficient. Finally, they reveal a shift in weighting and framing of
discussions of country priorities away from individual diseases toward general
resiliency of _health systems_ in the wake of the pandemic. Overall, the
results provide a warning (1) that eradication of specific diseases risks being
undercut by other priorities amid these political shifts in emphasis and (2) of
increased future tensions, as participants’ language around universal
healthcare diverges much more than their discussions when centered on a
specific disease such as poliovirus.

Authors:
* [Anonymous]


## Installation

### Data

<!-- TODO: -->
The data sets are available in this Git.

### Trained Models

The trained RoBERTa models are available at the following link: https://ucdavis.box.com/s/jjf28snloezaa23x0yb6yni4ru6rsi7u

The trained BERT models are available at the following link: https://ucdavis.box.com/s/n5sf620z73xxw7uqsit9mihqsmegntzk

### Software Dependencies

We *strongly recommend* using [Pixi][], a fast package manager based on the
conda ecosystem, to install the packages required by this repo. To install
Pixi, follow [the official instructions][pixi]. If you prefer not to use Pixi,
it's also possible to manually install the packages using conda or mamba.

[pixi]: https://pixi.sh/

The `pixi.toml` file in this repo lists required packages, while the
`pixi.lock` file lists package versions for each platform. When the lock file
is present, Pixi will attempt to install the exact versions listed. Deleting
the lock file allows Pixi to install other versions, which might help if
installation fails (but beware of inconsistencies between package versions).

To install the required packages, open a terminal and navigate to this repo's
directory. Then run:

```sh
pixi install
```

This will automatically create a virtual environment and install the packages.

To open a shell in the virtual environment, run:

```sh
pixi shell
```

You can run the `pixi shell` command from the repo directory or any of its
subdirectories. Use the virtual environment to run any commands related to this
repo. When you're finished using the virtual environment, you can use the
`exit` command to exit the shell.

> [!NOTE]
> If you're using Windows and Git Bash, the `pixi shell` command is [not yet
> supported][pixi-shell-win]. Instead, you can use the `pixi run` command to
> run commands in the virtual environment. See [the pixi
> documentation][pixi-basics] for examples of how to use `pixi run`.

[pixi-shell-win]: https://github.com/prefix-dev/pixi/issues/417
[pixi-basics]: https://pixi.sh/latest/basic_usage/

([back to top][top])


## Usage

<!-- TODO: -->
You can run the file...

Code for figures:  
* Fig 2: `/src/interp/2_descriptive.R`  
* Fig 3, 4: `/src/interp/1b_IG_summarize.R`  
* Fig 5: `/src/3b_subtopicsPlot.R`
* Fig 6: `/src/4b_fig6.R`


([back to top][top])


## File and Directory Structure

<!-- TODO: Remove this admonition and add details about where to download the
data -->
> [!IMPORTANT]
>
> Do not commit large files (> 1 MB) to the repository. Upload these to cloud
> storage (such as Google Drive or Box) instead.
>
> When you clone this repository, Git will not necessarily create directories
> that only contain large, untracked files (typically `data/` and `outputs/`).
> Instead you must manually create these directories and download their files
> from cloud storage.

The directory structure for the project is:

```
data/           Data sets
├── interim/    Intermediate, disposable data sets
├── processed/  Final data sets ready for analysis
└── raw/        Original, immutable data sets
docs/           Supporting documents
models/         Trained and serialized models
notebooks/      Notebooks (`.ipynb`, `.Rmd`, ...)
R/              R source code
src/            Python source code
.gitattributes  Paths Git should give special treatment
.gitignore      Paths Git should ignore
LICENSE         License for the project
pixi.lock       Exact description of Pixi environment (Python dependencies)
pyproject.toml  Project metadata file (including Python dependencies)
README.md       This file
```

<!--
The files in the `data/` directory are:

```

```
-->

([back to top][top])


