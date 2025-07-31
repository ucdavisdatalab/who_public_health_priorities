# Uncovering Public Health Priorities at the World Health Organization

[top]: #uncovering-public-health-priorities-at-the-world-health-organization

<!-- TODO: Eventually, add DOI -->
This repository contains code and technical documentation for the paper
_Uncovering Public Health Priorities at the World Health Organization_.
Abstract:

Delegates from national governments around the globe come together each year in the World Health Assembly (WHA), the decision-making body of the World Health Organization, to set a global agenda on public health priorities and coordinate responses to crises. Meeting outcomes shape health policy across both industrialized and developing countries. However, with thousands of statements made by hundreds of delegates across a wide range of topics, systematic collection and analysis of WHA deliberations has remained a challenge for researchers in social science and public health. We address this gap using a language modeling approach. We compile and classify delegate statements across seven major public health topics using fine-tuned Bidirectional Encoder Representations from Transformers (BERT) models, demonstrating superior results over traditional word frequency-based classifiers and a chat-based large language model. Our BERT classifiers achieve F1 scores ranging from 84\% to 98\%. We apply the best-performing models to thousands of WHA statements, producing a rich dataset that captures how countries articulate their public health priorities over time. By making these deliberations computationally accessible, our research opens new pathways for AI to support transparency in global health governance.


<!-- TODO: Get Kadee's GitHub username. Add ORCID iDs? -->
Authors:
* [Lauren Peritz][lauren]
* Katheryn Russ
* [Carl Stahmer][carl]
* [Xiao Hui Tai][xiao-hui]
* [Nick Ulle][nick]

[lauren]: https://github.com/lperitz
[kadee]: #
[carl]: https://github.com/cstahmer
[xiao-hui]: https://github.com/xhtai
[nick]: https://github.com/nick-ulle


## Installation

### Data

<!-- TODO: -->
The data sets are available separately at...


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
* Fig 2: `/src/2_descriptive.R`  
* Fig 3, 4: `/src/1b_IG_summarize.R`  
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


