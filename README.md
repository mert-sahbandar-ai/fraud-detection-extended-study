# Fraud Detection Across Three Datasets

Extended study for a research paper by Mert Sahbandar, supervised by Dr. Ali Güneş (Advanced Artificial Intelligence, Atlas University).

**Question:** does one simple, leakage-safe pipeline (a time-ordered split, class weighting, settings and decision threshold chosen on validation only) give consistent results in three different fraud settings, and how do logistic regression, random forest and XGBoost compare under it?

## Progress

| Phase | Content | Status |
|---|---|---|
| 1. Data exploration | Class balance, feature types, missing values, time column, split preview | ✅ Done |
| 2. Experiments | Same pipeline on all three datasets with class-weighted logistic regression | ✅ Done |
| 3. Baselines | Random forest and XGBoost on the same splits and metrics (3 × 3 comparison) | ✅ Done |
| 4. Writing | Paper: introduction, related work, method, experiments, results, discussion, conclusion | ⏳ Next |

## Datasets

| Dataset | Context | Transactions | Fraud rate | Time column |
|---|---|---:|---:|---|
| [ULB Credit Card Fraud](https://www.kaggle.com/datasets/mlg-ulb/creditcardfraud) | European card payments, 2 days | 284,807 | 0.173% | `Time` (seconds) |
| [IEEE-CIS Fraud Detection](https://www.kaggle.com/c/ieee-fraud-detection) | E-commerce transactions (Vesta), 182 days | 590,540 | 3.499% | `TransactionDT` (seconds) |
| [PaySim](https://www.kaggle.com/datasets/ealaxi/paysim1) | Simulated mobile money transfers, about 31 days | 6,362,620 | 0.129% | `step` (hours) |

The data files are **not** included. The notebooks download them from Kaggle with your own API token. The IEEE-CIS competition rules do not allow redistribution, so no data rows are printed in any notebook.

## Pipeline (identical for every dataset)

1. Sort by the time column and split 60 / 20 / 20 into train, validation and test. A boundary moves forward when needed so identical time values stay in one block.
2. Learn every preparation value from the training block only. Monetary amounts are `log1p`-transformed.
3. Train three class-weighted models: logistic regression (with standard scaling), random forest and XGBoost.
4. Choose each model's settings by average precision (AP) on validation, and its decision threshold by maximising F1 on validation. The threshold is then fixed.
5. Evaluate once on test: AP (main metric), ROC AUC, precision, recall, F1 and the confusion matrix, with 95% bootstrap intervals (1,000 resamples, fraud and legitimate rows resampled separately) and a paired bootstrap of the AP difference against logistic regression.

The AP of a random ranking equals the test fraud rate, so the fraud rate is reported next to every AP.

## Results

Test AP with 95% bootstrap interval. PaySim here is variant A (all transactions, with balance columns).

| Model | ULB | IEEE-CIS | PaySim |
|---|---|---|---|
| Logistic regression | 0.747 [0.643, 0.853] | 0.198 [0.190, 0.207] | 0.816 [0.806, 0.826] |
| Random forest | **0.812** [0.726, 0.892] | 0.471 [0.455, 0.486] | 0.951 [0.946, 0.955] |
| XGBoost | 0.793 [0.697, 0.876] | **0.473** [0.459, 0.488] | **0.971** [0.968, 0.974] |
| Random ranking (test fraud rate) | 0.0013 | 0.0344 | 0.0034 |

![Test AP by dataset and model](results/comparison_ap.png)

**Main findings**

- **The tree models are better than logistic regression on IEEE-CIS and PaySim** (paired AP difference +0.27 and +0.13 to +0.15, intervals well above 0). **On ULB the difference is not statistically clear:** the intervals include 0, because the test block holds only 75 frauds.
- **IEEE-CIS is the hardest dataset** (best AP about 0.47), consistent with real e-commerce data with 45% missing values. Logistic regression also drops much more than the trees from validation to test (AP 0.470 → 0.198).
- **PaySim results depend almost entirely on the balance columns.** Without them, AP falls from 0.95–0.97 to about 0.23 for the trees and 0.04 for logistic regression. The simulator empties the origin account in almost every fraud, so high PaySim scores should not be read as evidence that real mobile-money fraud is easy to detect.
- **Restricting PaySim to TRANSFER and CASH_OUT does not change the conclusions** (AP 0.826 / 0.957 / 0.969).

PaySim sensitivity (test AP):

| Model | A: all, with balances | B: all, without balances | C: TRANSFER and CASH_OUT only |
|---|---|---|---|
| Logistic regression | 0.816 | 0.039 | 0.826 |
| Random forest | 0.951 | 0.233 | 0.957 |
| XGBoost | 0.971 | 0.228 | 0.969 |

Full tables, thresholds, selected settings, feature importance and paired differences are in [`results/`](results) and in each notebook.

**Reproducibility check:** the logistic regression on ULB reproduces the original course project exactly (test AP 0.7473, C = 10, the same bootstrap interval), and a second independent run of the ULB notebook gave identical numbers.

## Repository structure

```
notebooks/
  01_data_exploration.ipynb   Phase 1, all three datasets
  02_ulb.ipynb                Phases 2-3, ULB
  03_ieee_cis.ipynb           Phases 2-3, IEEE-CIS
  04_paysim.ipynb             Phases 2-3, PaySim (variants A, B, C)
  05_comparison.ipynb         3 x 3 table, paired differences, figure (reads results/ only)
results/                      CSV and JSON results, precision-recall figures, comparison tables (CSV, Markdown, LaTeX)
reports/Phase1_Findings.pdf   Phase 1 summary
```

## How to run

1. Open a notebook in [Google Colab](https://colab.research.google.com) (**File → Upload notebook**).
2. Create a Kaggle API token under **Settings → API** on kaggle.com. For IEEE-CIS, also accept the competition rules on its **Data** tab.
3. Choose **Runtime → Run all** and paste the token when asked. It is kept in memory only and never saved in the notebook.
4. At the end, download the `results` folder from the Files panel. Put all result files in one `results/` folder and run `05_comparison.ipynb`.

Approximate run time on a free Colab machine (2 CPU cores): ULB about 15 minutes, IEEE-CIS about 1 to 1.5 hours, PaySim about 1.5 hours (three variants).

Versions used: Python 3.13.18, NumPy 2.4.6, pandas 2.2.3, scikit-learn 1.6.1, XGBoost 3.4.1. See [`requirements.txt`](requirements.txt).

## Use of AI tools

The code in this repository was written with Claude (Anthropic), with the supervisor's written agreement. I ran every notebook in Google Colab, checked the results and studied each step. The use of AI will also be declared in the paper.
