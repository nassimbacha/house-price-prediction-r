# House Price Prediction - Multiple Linear Regression in R
Modélisation prédictive des prix immobiliers | Collège La Cité, 2025

---

## Context / Contexte

**EN:** Academic project completed as part of the Applied Data Science program at Collège La Cité (Ottawa). The objective was to build a multiple linear regression model to predict house prices based on property characteristics.

**FR:** Projet académique réalisé dans le cadre du programme Sciences des données appliquées au Collège La Cité (Ottawa). L'objectif était de construire un modèle de régression linéaire multiple pour prédire les prix des maisons à partir de leurs caractéristiques.

---

## What was done

- Correlation and linearity analysis
  Two strong correlations were identified between independent variables (livingArea and rooms, r=0.734). Linearity between each predictor and the target variable was assessed using scatterplot matrices.

- Full regression model + assumptions verification (Shapiro-Wilk, Breusch-Pagan, Harvey-Collier)
  The initial model showed violations of normality, linearity and homoscedasticity. Each condition was tested both graphically and with statistical tests. No significantly influential observations were found (Cook's D < 0.077).

- Log transformation of the target variable (Box-Cox)
  Box-Cox analysis indicated lambda close to 0, justifying a log transformation of price. The transformation successfully corrected heteroscedasticity (Breusch-Pagan p > 0.05 after transformation).

- Variable selection: best subset (leaps) and stepwise AIC (MASS)
  Best subset selection evaluated models from 1 to 8 variables using Adj. R2, Cp and BIC criteria. The 5-variable model was retained over the 7-variable model because all its variables were significant. Stepwise AIC confirmed a similar result with a slightly higher R2 but included a non-significant variable (rooms).

- Polynomial and interaction terms tested and compared via ANOVA and AIC
  landValue was identified as the best candidate for a polynomial term based on graphical analysis (loess vs linear fit). A significant interaction was found between landValue and livingArea, improving Adj. R2 from 0.56 to 0.583. Both extensions were validated against the base model using ANOVA and AIC.

- Final prediction with 95% confidence interval
  The retained 5-variable model was used to predict the price of a new observation. Since the model predicts log(price), results were back-transformed using the exponential function.

Model retained: log(price) ~ lotSize + age + landValue + livingArea + bathrooms
Adj. R2 = 0.56 | Predicted price for test case: $137,753 (95% CI: $76,321 - $248,635)

---

## Ce qui a été fait

- Analyse des corrélations et de la linéarité
  Deux corrélations fortes ont été identifiées entre variables indépendantes (livingArea et rooms, r=0.734). La linéarité entre chaque prédicteur et la variable cible a été évaluée à l'aide de matrices de nuages de points.

- Modèle de régression complet + vérification des conditions (Shapiro-Wilk, Breusch-Pagan, Harvey-Collier)
  Le modèle initial présentait des violations de normalité, de linéarité et d'homoscédasticité. Chaque condition a été testée graphiquement et par des tests statistiques. Aucune observation significativement influente n'a été détectée (D de Cook < 0.077).

- Transformation logarithmique de la variable cible (Box-Cox)
  L'analyse Box-Cox a indiqué un lambda proche de 0, justifiant une transformation logarithmique du prix. Cette transformation a corrigé l'hétéroscédasticité (Breusch-Pagan p > 0.05 après transformation).

- Sélection de variables : meilleur sous-ensemble (leaps) et stepwise AIC (MASS)
  La sélection du meilleur sous-ensemble a évalué des modèles de 1 à 8 variables selon les critères R2 ajusté, Cp et BIC. Le modèle à 5 variables a été retenu face au modèle à 7 variables car toutes ses variables étaient significatives. Le stepwise AIC a confirmé un résultat similaire avec un R2 légèrement supérieur mais incluant une variable non significative (rooms).

- Termes polynomial et d'interaction testés et comparés via ANOVA et AIC
  landValue a été identifiée comme meilleur candidat pour un terme polynomial par analyse graphique (loess vs ajustement linéaire). Une interaction significative a été trouvée entre landValue et livingArea, améliorant le R2 ajusté de 0.56 à 0.583. Les deux extensions ont été validées par rapport au modèle de base via ANOVA et AIC.

- Prédiction finale avec intervalle de confiance à 95%
  Le modèle retenu à 5 variables a été utilisé pour prédire le prix d'une nouvelle observation. Comme le modèle prédit log(prix), les résultats ont été retransformés par la fonction exponentielle.

Modèle retenu : log(prix) ~ lotSize + age + landValue + livingArea + bathrooms
R2 ajusté = 0.56 | Prix prédit pour l'observation test : 137 753 $ (IC 95% : 76 321 $ - 248 635 $)

---

## Tools / Outils

R - leaps, MASS, car, lmtest, GGally, ggplot2, performance, lm.beta

---

## Files / Fichiers

- SCRIPT_PROJET_UA3_VF.R : annotated R script / script R annoté
- Projet_UA3.csv : dataset (1,728 observations)
