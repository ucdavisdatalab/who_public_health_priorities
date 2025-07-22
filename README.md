# Uncovering Public Health Priorities at the World Health Organization

[top]: #uncovering-public-health-priorities-at-the-world-health-organization

<!-- TODO: Eventually, add DOI -->
This repository contains code and technical documentation for the paper
_Uncovering Public Health Priorities at the World Health Organization_.
Abstract:

> Delegates from national governments around the globe come together each year
> in the World Health Assembly (WHA), the decision-making body of the World
> Health Organization. During meetings, the delegates deliberate public health
> priorities, collaborate on crises, allocate scarce resources to health
> interventions, and set a long-term international agenda toward global goals
> (e.g. eradication of poliovirus). The decisions that emerge are highly
> consequential for public health in industrialized and developing countries
> alike. Yet with hundreds of country delegates making thousands of
> statements on numerous topics, these meetings cannot be easily analyzed at
> scale. We propose a language modeling approach to trace country priorities
> over time by classifying their statements over a breadth of topics. We
> demonstrate the superior performance of fine-tuned bidirectional encoder
> representation transformer (BERT) models as compared to machine learning
> models based on word frequency, and a chat-based large language model. With
> classification performance in the 84 − 98% range for F1 scores, we then apply
> our approach to classify thousands of WHA text passages across seven major
> topics. We provide a rich description of countries’ health priorities at the
> WHA over time and an analysis of the specific issues they highlight for
> funding need and coordinated response.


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
* Fig 4: `/src/1b_IG_summarize.R`  
* Fig 5 and 6: `/src/3b_subtopicsPlot.R`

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


