# Uncovering Shifts in Public Health Priorities at the World Health Organization during the COVID-19 Pandemic

[top]: #uncovering-public-health-priorities-at-the-world-health-organization

<!-- TODO: Eventually, add DOI -->
This repository contains code and technical documentation for the paper
_Uncovering Shifts in Public Health Priorities at the World Health Organization
during the COVID-19 Pandemic_.

Abstract:

With thousands of diplomatic statements on diverse topics, the systematic
analysis of World Health Assembly meetings has remained a challenge, leaving
researchers without a clear historical record of country positions on public
health issues. We analyze the deliberations of World Health Assembly
proceedings from 2016-2023. We use natural language processing to quantify the
emphasis on seven different key topic areas and show the usefulness of these
classifications in understanding governance by analyzing one of the most
prominent, infectious disease. Trained BERT-based models perform with precision
compared to more computationally-intensive chat-based models in our setting,
and allow greater interpretability by allowing identification of exactly which
words and phrases it uses to determine the topic areas of passages from WHA
meeting summaries. The results uncover a growing emphasis on _universal access
to healthcare_ (especially through primary care) over the period. During the
pandemic itself, we document the shift in debate toward concerns around whether
intellectual property rights should be fully applied during a public health
emergency and the degree to which existing flexibilities within the World Trade
Organization Agreement on Trade-Related Aspects of Intellectual Property Rights
are sufficient. Finally, they reveal a shift in weighting and framing of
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

### Data and Trained Models

Most data are included in this repository. The trained BERT and RoBERTa models
and some large intermediate files are stored in public Box folders. See
[Large files](#large-files) for the download links and where to place each
file.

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

See [`WORKFLOWS.md`](WORKFLOWS.md) for details about how to run the code.

Code for figures and tables in the main paper:
* Fig 3, 4: `src/comparison/1_modelcomparison_fig3and4.R`
* Table 1: `src/comparison/2_modelcomparison_table1.R`
* Fig 5: `src/interp/2_descriptive.R`
* Fig 6, 7: `src/interp/1b_IG_summarize.R`
* Fig 8: `src/interp/3b_subtopicsPlot.R`
* Fig 9: `src/interp/3c_subtopicsIncome.R`
* Fig 10: `src/interp/4b_fig6.R`

Code for figures and tables in the supplementary material:
* Fig S2: `src/interp/4b_fig6.R`
* Table S1: `src/text_prep/4_training_tableS1.R`
* Table S2: `src/text_prep/5_training_tableS2.R`
* Table S3: `src/comparison/3_randomforest_tableS3.py`
* Table S5: `src/comparison/4_modelcomparison_tableS5.R`

Tables S4 and S6 were compiled by hand through qualitative collection and
interpretation of information, so no code produces them.


([back to top][top])


## File and Directory Structure

### Large files

Most data needed to reproduce the paper's figures and tables are included in
this repository. The following large files are stored in public
Box folders instead:

* Trained BERT and RoBERTa models (place them in `models/`):
  https://ucdavis.box.com/s/57ozu2gfmm4sgu6620l6o9of8vn6qxcz
* Per-topic BERT classifier outputs (place them in `data/interim/bert/`):
  https://ucdavis.box.com/s/butxpdek10n9kiqs9f7lvmoacuxbnxpy
* Per-topic RoBERTa classifier outputs (place them in `data/interim/roberta/`):
  https://ucdavis.box.com/s/k551hy1b5yjeeymdnt24ew0iko25rrz2

When you clone this repository, Git will not create `models/`, so create it
and download the models into it.

The directory structure for the project is:

```
configs/            Model configs
data/               Data sets
├── interim/        Intermediate data sets
├── processed/      Final data sets ready for analysis
└── raw/            Original, immutable data sets
figures/            Figures and tables written by the scripts
models/             Trained BERT and RoBERTa models (download; see Large files)
notebooks/          Notebooks (`.ipynb`, `.Rmd`, ...)
outputs/            Outputs of the text preparation pipeline
src/                Python and R source code
├── bert_roberta/   Code to classify WHA documents by category
├── comparison/     Code to compare classifier performance (figures & tables)
├── datalab/who/    Our Python package
├── interp/         Code to generate interpretability results & figures
└── text_prep/      Code to prepare WHA documents for analysis
.gitattributes      Paths Git should give special treatment
.gitignore          Paths Git should ignore
LICENSE.md          License for the project
pixi.lock           Exact description of Pixi environment (Python dependencies)
pyproject.toml      Project metadata file (including Python dependencies)
README.md           This file
WORKFLOWS.md        How to run the code, with workflow diagrams
```

<!--
The files in the `data/` directory are:

```

```
-->

([back to top][top])


