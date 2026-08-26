# N8-RF-PCNSL

**N8-RF-PCNSL** is a Shiny-based prediction tool designed to provide biopsy-free diagnostic support for **primary central nervous system lymphoma (PCNSL)** using cerebrospinal fluid (CSF) ctDNA mutation profiles.

This repository contains the source code and trained random forest model associated with the study.

## Online Application

The N8-RF-PCNSL web application is publicly accessible at:

https://n8-rf-pcnsl.shinyapps.io/n8-rf-pcnsl/

No local installation is required to use the online application.

## N8-RF Model

The N8-RF-PCNSL random forest model uses eight binary mutation features:

* MYD88
* PIM1
* CD79B
* GNA13
* IRF4
* DTX1
* KMT2D
* B2M

Each gene is entered as either **mutated** or **wild type**.

The model outputs:

* Predicted class: PCNSL or Not PCNSL
* Predicted probability of PCNSL

## Optional CSF IL-10 Interpretation

CSF IL-10 can optionally be entered using a cutoff of **5 pg/mL**.

IL-10 is **not an input feature of the random forest model**. Instead, it is used as an additional rule-based interpretation together with the N8-RF prediction.

The combined interpretation is defined as:

* N8-RF predicts PCNSL **or** CSF IL-10 ≥ 5 pg/mL → PCNSL
* N8-RF predicts Not PCNSL **and** CSF IL-10 < 5 pg/mL → Not PCNSL

If IL-10 is not provided, only the N8-RF prediction is reported.

## Repository Structure

```text
N8-RF-PCNSL/
├── app.R
├── rf_model_v2.rds
├── README.md
└── www/
    └── PCNSL_pic.png
```

* `app.R` — Source code for the Shiny application
* `rf_model_v2.rds` — Trained random forest model
* `www/PCNSL_pic.png` — Image used by the Shiny application

## Requirements

To run the application locally, R and the following packages are required:

```r
install.packages(c(
  "shiny",
  "shinythemes",
  "randomForest"
))
```

## Running Locally

Clone this repository:

```bash
git clone https://github.com/YOUR-USERNAME/N8-RF-PCNSL.git
```

Enter the project directory:

```bash
cd N8-RF-PCNSL
```

Then launch R from the project directory and run:

```r
shiny::runApp()
```

Alternatively, open `app.R` in RStudio and click **Run App**.

## Disclaimer

This tool has not been validated in prospective clinical trials and is provided for **research purposes only**.

It should not be used for clinical diagnosis, treatment decisions, or other direct clinical applications.
