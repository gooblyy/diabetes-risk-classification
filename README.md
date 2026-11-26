# Diabetes Risk Classification

Can a handful of self-reported health indicators flag people likely to have diabetes or prediabetes? This project compares four classifiers in R on 70,692 responses to the CDC's 2015 Behavioral Risk Factor Surveillance System (BRFSS) survey.

> Coursework project for an introductory data science module at the National University of Singapore. Full write-up: [`report.pdf`](report.pdf) (revised after submission; see [Revisions](#revisions-since-submission)).

---

## Data

[Diabetes Health Indicators Dataset](https://www.kaggle.com/datasets/alexteboul/diabetes-health-indicators-dataset) (Kaggle, cleaned from CDC BRFSS 2015), balanced file: `diabetes_binary_5050split_health_indicators_BRFSS2015.csv`

- 70,692 respondents, split 50/50 between no diabetes (0) and prediabetes or diabetes (1)
- 21 indicators: blood pressure, cholesterol, BMI, general and physical health, age, lifestyle and healthcare access

## Approach

1. **Feature screening:** boxplots for numeric and ordinal variables, and odds ratios for binary variables. Seven features with the strongest association were kept: `GenHlth`, `HighBP`, `Age`, `PhysHlth`, `CholCheck`, `HeartDiseaseorAttack` and `DiffWalk`.
2. **Train/test split:** 5:1, stratified so both sets stay 50/50.
3. **Models:** k-nearest neighbours (k = 12, standardised inputs), decision tree (depth 5), naive Bayes and logistic regression (threshold 0.5).
4. **Evaluation:** true positive rate (TPR, prioritised so cases aren't missed), precision and ROC AUC. The two strongest models were then compared with stratified 6-fold cross-validation.

## Results

Held-out test set (11,782 respondents):

| Model | TPR | Precision | AUC |
|---|---|---|---|
| kNN (k = 12) | **0.767** | 0.702 | – |
| Decision tree | 0.610 | **0.742** | 0.699\* |
| Naive Bayes | 0.720 | 0.716 | 0.783 |
| Logistic regression | 0.734 | 0.716 | **0.794** |

\*Computed from hard class labels, so it understates the tree's true ranking ability.

![ROC curves for the decision tree, naive Bayes and logistic regression](roc_curves.png)

6-fold cross-validation (means):

| Model | TPR | Precision | AUC |
|---|---|---|---|
| Naive Bayes | 0.726 | 0.716 | 0.783 |
| Logistic regression | **0.740** | **0.720** | **0.798** |

**Logistic regression was selected.** It beat naive Bayes on every metric in cross-validation, and all seven predictors were significant (p < 2×10⁻¹⁶). kNN catches the most cases (highest TPR) but has the lowest precision. The decision tree is the most precise but misses about 39% of cases, which is the error that matters most for screening.

## Limitations

- **k was tuned on the test set**, and the test inputs were standardised with their own mean and standard deviation rather than the training set's. Both make kNN's test performance optimistic.
- **Features were screened one at a time on the full dataset** before splitting. Univariate screening can drop variables that matter jointly (BMI was excluded), and screening before the split leaks a little information into the test set.
- **The 50/50 balanced sample isn't the real population** (diabetes prevalence is far lower), so precision would be substantially lower in practice.
- **The data is self-reported survey responses**, not clinical measurements.

## Revisions since submission

Two bugs in the original code were fixed after the project was submitted, and `report.pdf` has been revised to match. Pages 1–4 are as submitted. On pages 5–6, Figures 6–8 and the text discussing them were updated with results from rerunning the corrected script (`set.seed(1101)`), so they differ from the submitted version.

The bugs:

- For the decision tree, naive Bayes and logistic regression, the confusion matrix was built as `table(predicted, actual)` but read as `table(actual, predicted)`, so TPR and precision were swapped.
- In the logistic regression cross-validation loop, predictions from the earlier train/test split were reused instead of being recomputed for each fold, so the cross-validated TPR and precision were invalid. Cross-validated AUC was unaffected.

## Running it

1. Download `diabetes_binary_5050split_health_indicators_BRFSS2015.csv` from Kaggle and save it in this folder as `diabetes_5050.csv`.
2. Run `diabetes_classification.R` in R or RStudio (about 2 minutes; kNN is the slow step).

Required packages:

```r
install.packages(c("rpart", "rpart.plot", "class", "e1071", "ROCR"))
```

**Tools:** R, rpart, class, e1071, ROCR
