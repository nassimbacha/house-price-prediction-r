
# Modélisation prédictive par régression linéaire multiple ----------------

# Prédire les prix des maisons en utilisant le jeu de données proj --------

# importation et analyse du jeu de donnees


donnee <- read.csv("C:/Users/tazir/SCIENCE DES DONNEES APPLIQUEES/ETAPE_2/STAT/UA3/PROJETUA3/Projet_UA3.csv")
install.packages("ggplot2")
head(donnee)
str(donnee)
summary(donnee)

# Question1: corrélation entre les variables du jeu de données ------------

library(GGally)
ggpairs(donnee)

## ici on a 2 variables fortement correlees (living area et rooms r=0.734)

# Question2: Étudier la linéarité entre la variable dépendante et les variablriables independantes --------

library(car)
scatterplotMatrix(donnee,
                  smooth = FALSE, 
                  regLine = list(col = 'red'))


# Question3: modèle de régression linéaire multiple expliquant   ------------------------

modele <- lm(price ~ ., data = donnee)
summary(modele)


#les variables firep et pctCol  ne sont pas significatives
#le modele explique la variable prix a 0.6272 (62.72%) et 
#globalement tres significative

# QUESTION 4 Conditions d'application ---------------------------------------------------

#Etape 1: VERIFICATION GRAPHIQUE

#genere un qq plot pour verifier la normalite
plot(modele, which = 2)
#visuellement les point  s'eloignent de la droite de normalite

# Linearite
plot(modele, which = 1)
#on observe que la linearite n'est pas respectee


#residus standardises homocedasticite
plot(modele, which = 3)
#le trait n'est pas en forme horizontale,
#on constate graphiquement une heterocedasticite, les residus sont repartis de facon non homogenes

#valeurs influentes

library(car)
influencePlot(modele)

#Aucune observation n’a Cook’s D > 0.077, donc :ne depassent pas 1, 
#Pas de point extremement influente,
#Mais la valeur 1202 (0.077) est nettement plus influente que les autres 

#De facon globale, pas de valeurs significativement influentes


#Etape2:  verification avec les tests statistiques ---------------------------------------------


#Multicolinearite (exprime la corrleation entre les variables independantes)
library(performance)
check_collinearity(modele)
#Absence de vif(facteur d'influence de la variance) >5 pas de correlation inter-variables

#Homocedasticite BPTEST
library(lmtest)
bptest(modele)
#H0 : Homocedasticite, H1: Heterocedasticite
#P value <0.05 ,rejet de H0,  H1 on remarque une heterocedsticite

#La linearite
library(lmtest)
harvtest(modele)
#H0: linearite respectee, H1: Linearite non respectee
#P value <0.05 , H1 la linearite est non respectee

#Normalite des resiuds
shapiro.test(residuals(modele))
#H0: Normalite respectee, H1: Normalite non respectee
#P value <0.05 , H1 normalite non respectee



#on doit verifier si on effectue un changement de variable
#on utilise le box cox test
library(MASS)
boxCox(modele)

#---------------------Decision d'appliquer le logarithme pour traiter l'heterocedasticite
# le lamda est proche de 0, on choisi de faire une transformation logarothmique


donnee$price <- log(donnee$price) # on transforme la variable price en log

modele_log <- lm(price ~ ., data = donnee)
donnee$price

bptest(modele_log)
#on remarque que la p value est >0.05 ce qui traite le probleme de l'heterocedasticite

#ce modele ameliore l'homocedsticite apres l'avoir compare avec le modele sqrt

summary(modele_log)

#Apes le changement de variable, on constate que :
#on a 3 variables qui n 'ont pas un effet significatif sur le prix:
#beds, firep,rooms
#R2 ajuste = 0.5606, le modele explique 56.06% du prix
#Le modele est globalement significatif p value<0.05


# Question5: Methodes de selection du meilleur sous-ensemble (best subset selection)---------------

library(leaps)

M <- regsubsets(price ~., data = donnee) 
summary <- summary(M)
summary

#regsubset propose les 8 meilleurs modeles allant de 1 a 8 variables.

plot(M) #Visualisation graphique du BIC

cbind(summary$which, 
      round(cbind(Adjr2=summary$adjr2, 
                  Cp =summary$cp, 
                  BIC = summary$bic),3))

#le c bind va nous permettre de mettre les parametre d'evaluation dans un seul tableau
#R2 ajusted, le Cp et le BIC

# bic nous oriente vers un modele a 5 variables, cp et R2 nous oriente vers le modele a 7 variables
# Apres analyse approfondi des 2 modeles, nous avons choisi le modele a 5 variables parce que ce modele contient
#le plus de variables significatives

model_7vars <- lm(price ~ lotS + age + lValue + lingA + pctCol + baths + rooms, data = donnee)
summary(model_7vars)

MODEL_Final <- lm(price~ lotS + age + lValue +lingA + baths, data = donnee)
summary(MODEL_Final)

# Avec MODEL_Final, toutes les variables sont significatives, le R2 est a 56%, le modele est globalement significatif

#visualiser les Betas standards
library(lm.beta)
lm.beta(MODEL_Final)


# Question6 Autre methode de selection  des variables-------------------------------------

library(MASS)
model_stepwise<- stepAIC(modele, direction = "both")
summary(model_stepwise)

#le modele propose par le package MASS nous propose un modele a 7 variables
# la variable "rooms" est non  significative , le R2 est legerement superieur au modele a 5 variables


#QUESTION7

#Avant de proposer un modele polynomial, il faut identifier graphiquement les variables qui ont une
#relation non lineaire avec la variable dependante et selectionner une seule 
#pour le modele

#Etape 1 : mettre les variable dans une seule colonne, dans un tableau


library(reshape2)
model_long <- reshape2::melt(donnee, id.vars = "price")  
head(model_long)


library(ggplot2)
ggplot(model_long)+
  aes(x= value, y = price)+
  geom_point()+
  geom_smooth(method = 'lm', se = F, color = 'blue')+
  geom_smooth(method = 'loess', se = F, color = 'red')+
  facet_wrap(~variable, scales = 'free_x')

#On va identifier graphiquement les variables qui ne sont pas lineaire
# avec la variable cible
#La droite bleue ajustement lineaire

#la courbe rouge est une methode d'ajustement  non parametrique
#elle s'adape au nuage de point
#on utilise dans le graphique la methode loess
#on va identifier la courbe qui ne suit pas la courbe lineaire
#et pour finalement selectionner le bon candidats pour un ajustement polynomlial


#Apres observation des graphique lValue(valeur fonciere) parait le meilleur candidat pour une transformation polynomiale

MODEL_Polynomial <- lm(price~ lotS + age + poly(lValue, 2, raw = TRUE) +lingA + baths, data = donnee)
# le but cette fonction est de transformer la variable lValue en un polynom de deuxieme degre
#poly(lValue, 2, raw = TRUE)

library(lmtest)
bptest(MODEL_Polynomial)
harvtest(MODEL_Polynomial)

summary(MODEL_Polynomial)

#comparaison des modeles

AIC(MODEL_Final, MODEL_Polynomial)
anova(MODEL_Final, MODEL_Polynomial)


#Question8 : Un effet d'interaction peut - il ameliorer le modele?

#Etap1 : compraison graphique par paires de variables

## Visualisation : variable lotS et la varaible age
## avec ggplot()
library(ggplot2)
ggplot(donnee)+
  aes(x= lotS, y = price, color = cut(age, breaks =2))+
  geom_point()+
  geom_smooth(method = 'lm', formula = y~x, se = F)

#pas de forte interaction


##lotS et lingA

ggplot(donnee, aes(x = lotS, y = price, 
                 color = cut(lingA, breaks =2 ))) + 
  geom_point() + 
  geom_smooth(method = "lm", se = FALSE)

## Interaction possible entre lotS et lingA
##on genere le modele MODEL_INTER_2 pour verifier


## lotS et lValue
ggplot(donnee, aes(x = lotS, y = price, 
                   color = cut(lValue, breaks =2 ))) + 
  geom_point() + 
  geom_smooth(method = "lm", se = FALSE)

##On remarque une interaction entre lotS et lValue


## lotS et baths
ggplot(donnee, aes(x = lotS, y = price, 
                   color = cut(baths, breaks =2 ))) + 
  geom_point() + 
  geom_smooth(method = "lm", se = FALSE)
#Faible interaction

##age + lValue

ggplot(donnee, aes(x = lValue, y = price, 
                   color = cut(age, breaks =2 ))) + 
  geom_point() + 
  geom_smooth(method = "lm", se = FALSE)
#Faible ou pas d'interaction

#lValue +lingA
ggplot(donnee, aes(x = lValue, y = price, 
                   color = cut(lingA, breaks =2 ))) + 
  geom_point() + 
  geom_smooth(method = "lm", se = FALSE)

#Forte interaction entre les 2 variables 
#pour cette interaction on va modifier le modele pour verifier on va generer MODEL_INTER_1


###justification du choix d'interaction 

MODEL_INTER_1 <- lm(price~ lotS + age + lValue*lingA + baths, data = donnee)
summary(MODEL_INTER_1)

MODEL_INTER_2 <- lm(price~ lotS*lingA + age + lValue + baths, data = donnee)
summary(MODEL_INTER_2)

#On a choisi le modele MODEL_INTER_1 etant donne que le R2 = 0.583 > 0.56 (MODEL_INTER_2)

#comparaison des modeles (demontrer statistiquement)

AIC(MODEL_Final, MODEL_INTER_1)
anova(MODEL_Final, MODEL_INTER_1)

#On confirme le choix de MODEL_INTER_1 avec test AIC et ANOVA


#QUESTION 9

#prediction
xnew <- data.frame(lotS = 1, 
                   age = 25, 
                   lValue = 14000, 
                   lingA = 1000,
                   baths = 1.5 )
xnew

predict(MODEL_Final,
        xnew,
        interval = "pred")
# 
#fit 11.83322     lwr 11.2427     upr 12.42374
#pour la valeur fit c la valeur predite de log(y) et lwr et upr ce sont les bornes de notre 
#intervalee de prediction
#Puisque le modèle prédit log(price), il faut exponentier les valeurs pour revenir au prix en dollars

exp(11.83322)  # ≈ 137753.3 $
exp(11.2427)   # ≈ 76320.74 $
exp(12.42374)   # ≈ 248634.7 $

#Pour cette maison, le prix de vente prévu est d’environ 137753.3 $
#On est 95 % confiants que le prix réel se situe entre ≈ 76320.74 $ et ≈  248634.7