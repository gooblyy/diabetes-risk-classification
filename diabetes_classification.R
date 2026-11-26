# Diabetes risk classification: kNN, decision tree, naive Bayes and logistic regression
# Data: diabetes_binary_5050split_health_indicators_BRFSS2015.csv (Kaggle), saved as diabetes_5050.csv
# Confusion matrices are table(actual, predicted): TPR = [2,2]/row 2 sum, precision = [2,2]/column 2 sum

set.seed(1101)
data=read.csv('diabetes_5050.csv')
head(data)
attach(data)
dim(data)
names(data)

#libraries
library("rpart")
library("rpart.plot")
library(class)
library(e1071)
library(ROCR)

#choosing feature variables
  #quantitative variables
boxplot(BMI ~ Diabetes_binary) 

boxplot(MentHlth~Diabetes_binary)

boxplot(PhysHlth~Diabetes_binary) #include this

#ordinal input variables
#GenHlth
boxplot(GenHlth~Diabetes_binary)
tab=prop.table(table(GenHlth,Diabetes_binary),'GenHlth');tab

#Age
boxplot(Age~Diabetes_binary)
tab=prop.table(table(Age,Diabetes_binary),'Age');tab

#Education
boxplot(Education~Diabetes_binary)
tab=prop.table(table(Education,Diabetes_binary),'Education');tab

#categorical variables with only 2 categories
  #HighBP
tab=prop.table(table(HighBP,Diabetes_binary),'HighBP');tab
a=tab[4]/(1-tab[4]) #odds of having diabetes if highbp=1 
b=tab[3]/(1-tab[3]) #odds of having diabetes if highbp=0
or=a/b ; or

  #HighChol
tab=prop.table(table(HighChol,Diabetes_binary),'HighChol');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #CholCheck
tab=prop.table(table(CholCheck,Diabetes_binary),'CholCheck');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #Smoker
tab=prop.table(table(Smoker,Diabetes_binary),'Smoker');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #Stroke
tab=prop.table(table(Stroke,Diabetes_binary),'Stroke');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #HeartDiseaseorAttack
tab=prop.table(table(HeartDiseaseorAttack,Diabetes_binary),'HeartDiseaseorAttack');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #PhysActivity
tab=prop.table(table(PhysActivity,Diabetes_binary),'PhysActivity');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #Fruits
tab=prop.table(table(Fruits,Diabetes_binary),'Fruits');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #Veggies
tab=prop.table(table(Veggies,Diabetes_binary),'Veggies');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #HvyAlcoholConsump
tab=prop.table(table(HvyAlcoholConsump,Diabetes_binary),'HvyAlcoholConsump');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #AnyHealthcare
tab=prop.table(table(AnyHealthcare,Diabetes_binary),'AnyHealthcare');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #NoDocbcCost
tab=prop.table(table(NoDocbcCost,Diabetes_binary),'NoDocbcCost');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #DiffWalk
tab=prop.table(table(DiffWalk,Diabetes_binary),'DiffWalk');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or

  #Sex
tab=prop.table(table(Sex,Diabetes_binary),'Sex');tab
a=tab[4]/(1-tab[4]) 
b=tab[3]/(1-tab[3])
or=a/b ; or


#based on analysis of association between response and input variables, 
#choose to include PhysHlth, Age, GenHlth, HighBP,CholCheck,HeartDiseaseorAttack,DiffWalk

diabetes=data[,c("Diabetes_binary","PhysHlth","Age","GenHlth","HighBP","CholCheck",'HeartDiseaseorAttack',"DiffWalk")]

#################################################
#split data into train & test data - ratio of 5:1

data1 = diabetes[which(Diabetes_binary==1),] # data for Diabetes_binary==1 
dim(data1)[1]/6 #5891 observations for test
test1index=sample(1:dim(data1)[1],5891)
test1=data1[test1index,]
train1=data1[-test1index,]

data2 = diabetes[which(Diabetes_binary==0),] # data for Diabetes_binary==0
test2index=sample(1:dim(data2)[1],5891)
test2=data2[test2index,]
train2=data2[-test2index,]

test=rbind(test1,test2)
train=rbind(train1,train2)

####building models/classifiers######
  #knn
trainX=scale(train[,-1])
trainY=train[,1]
testX=scale(test[,-1])
testY=test[,1]

  #choose k
tpr=numeric(15)
precision=numeric(15)

for (i in 1:15){
  knn.pred=knn(trainX,testX,trainY,k=i)
  confusion.matrix=table(testY,knn.pred)
  tpr[i]=confusion.matrix[2,2]/sum(confusion.matrix[2,])
  precision[i]=confusion.matrix[2,2]/sum(confusion.matrix[,2])
}
tpr
precision
cbind(tpr,precision)

  #choose k=12 with relatively large tpr and precision
tpr[12]
precision[12]

  #decision tree
dt.model<- rpart(Diabetes_binary ~ ., 
             method="class", 
             data=train,
             control=rpart.control(maxdepth=5),
             parms=list(split='information'))

rpart.plot(dt.model, type=4, extra=2, clip.right.labs=FALSE, varlen=0)
pred.dt = predict(dt.model, newdata = test[,-1], type = 'class')
confusion.matrix=table(test[,1], pred.dt)
tpr.dt=confusion.matrix[2,2]/sum(confusion.matrix[2,])
precision.dt=confusion.matrix[2,2]/sum(confusion.matrix[,2])
tpr.dt
precision.dt

  #roc/auc for dt
pred.dt= predict(dt.model, test[,-1], type='class')
pred.dt= as.numeric(paste(pred.dt))

pred_dt = prediction(pred.dt, test[,1])
roc_dt = performance(pred_dt, measure="tpr", x.measure="fpr")
plot(roc_dt, col='red')
auc.dt <- performance(pred_dt , "auc")@y.values[[1]]; auc.dt

  #naive bayes
nb.model <- naiveBayes(Diabetes_binary ~.,train)

pred.nb <- predict(nb.model,test[,-1])
confusion.matrix=table(test[,1], pred.nb)
confusion.matrix
tpr.nb=confusion.matrix[2,2]/sum(confusion.matrix[2,])
precision.nb=confusion.matrix[2,2]/sum(confusion.matrix[,2])
tpr.nb
precision.nb

  #ROC/auc for nb
pred.nb <- predict(nb.model, test[,-1],type='raw')
score <- pred.nb[, 2]
pred_nb <- prediction(score, test[,1])
roc_nb = performance(pred_nb, measure="tpr", x.measure="fpr")
plot(roc_nb,  col = "red") 
auc.nb <- performance(pred_nb , "auc")@y.values[[1]]; auc.nb

  #logistic regression
lr.model<- glm( Diabetes_binary ~., data =train,family = binomial)
summary(lr.model)

pred.lr=predict(lr.model, newdata = test[,-1], type = 'response')
pred_log = prediction(pred.lr, test[,1])
roc_log = performance(pred_log, measure="tpr", x.measure="fpr")
plot(roc_log, col = "red")

auc1 = performance(pred_log , measure ="auc")
auc1@y.values[[1]]


  #choose threshold
alpha <- round (as.numeric(unlist(roc_log@alpha.values)) ,4)
length(alpha) 
fpr <- round(as.numeric(unlist(roc_log@x.values)) ,4)
tpr <- round(as.numeric(unlist(roc_log@y.values)) ,4)

# adjust margins and plot TPR and FPR
par(mar = c(5 ,5 ,2 ,5))

plot(alpha ,tpr , xlab ="Threshold", xlim =c(0 ,1) ,
     ylab = "True positive rate ", type ="l", col = "blue")
par( new ="True")
plot(alpha ,fpr , xlab ="", ylab ="", axes =F, xlim =c(0 ,1) , type ="l", col = "red" )
axis( side =4) # to create an axis at the 4th side
mtext(side =4, line =3, "False positive rate")
text(0.4 ,0.18 , "FPR")
text(0.7 ,0.7 , "TPR")
#choose threshold=0.5
pred.lr=ifelse(pred.lr>0.5,1,0)
confusion.matrix=table(test[,1], pred.lr)
tpr.lr=confusion.matrix[2,2]/sum(confusion.matrix[2,])
precision.lr=confusion.matrix[2,2]/sum(confusion.matrix[,2])
tpr.lr
precision.lr

#plot roc curves of all classifiers (also saved as roc_curves.png)
png('roc_curves.png', width=1600, height=1300, res=220)
plot(roc_dt, col='blue',main='ROC Curve of Models/Classifiers')
plot(roc_nb,  add=TRUE) 
plot(roc_log, add=TRUE,col='red')
legend("bottomright", c("Decision Tree","Naive Bayes","Logistic Regression"),col=c('blue',"black",'red'), lty=1)
dev.off()

####select naive-bayes and logistic regression for n-folds validation###

n_folds = 6 #divisible by no. of responses

folds_j_1 <- sample(rep(1:n_folds, length.out = 35346 ))  # Diabetes_binary==1
folds_j_2 <- sample(rep(1:n_folds, length.out = 35346 )) # Diabetes_binary==0

data1 = diabetes[which(Diabetes_binary==1),] # data for Diabetes_binary==1
data2 = diabetes[which(Diabetes_binary==0),] # data for Diabetes_binary==0

#naive bayes
pre_nb=numeric(n_folds) #precision
tpr_nb=numeric(n_folds)
auc_nb=numeric(n_folds)

for (j in 1:n_folds) {
  test1 <- which(folds_j_1 == j)
  test2 <- which(folds_j_2 == j)
  
  train.1=data1[ -test1, ]
  train.2=data2[ -test2, ]
  
  train = rbind(train.1, train.2) # this is the training data set
  test = rbind(data1[test1,], data2[test2,]) # test data 
  
  
  nb.model <- naiveBayes(Diabetes_binary ~.,train)
  
  pred.nb <- predict(nb.model,test[,-1])
  confusion.matrix=table(test[,1], pred.nb)
  tpr_nb[j]=confusion.matrix[2,2]/sum(confusion.matrix[2,])
  pre_nb[j]=confusion.matrix[2,2]/sum(confusion.matrix[,2])
  
  pred <- predict(nb.model, test[,-1],type='raw')
  score <- pred[, 2]
  pred_nb <- prediction(score, test[,1])
  roc_nb = performance(pred_nb, measure="tpr", x.measure="fpr")
  plot(roc_nb,  col = "red") 
  auc_nb[j] <- performance(pred_nb , "auc")@y.values[[1]]
}
tpr_nb
pre_nb
auc_nb
meantpr_nb=mean(tpr_nb); meantpr_nb
meanpre_nb=mean(pre_nb); meanpre_nb
meanauc_nb=mean(auc_nb); meanauc_nb

#logistic regression
pre_lr=numeric(n_folds) #precision
tpr_lr=numeric(n_folds)
auc_lr=numeric(n_folds)

for (j in 1:n_folds) {
  test1 <- which(folds_j_1 == j)
  test2 <- which(folds_j_2 == j)
  
  train.1=data1[ -test1, ]
  train.2=data2[ -test2, ]
  
  train = rbind(train.1, train.2) # this is the training data set
  test = rbind(data1[test1,], data2[test2,]) # test data 
  
  
  lr.model<- glm( Diabetes_binary ~., data =train,family = binomial)
  
  pred.prob=predict(lr.model, newdata = test[,-1], type = 'response')
  pred.lr=ifelse(pred.prob>0.5,1,0)
  confusion.matrix=table(test[,1], pred.lr)
  tpr_lr[j]=confusion.matrix[2,2]/sum(confusion.matrix[2,])
  pre_lr[j]=confusion.matrix[2,2]/sum(confusion.matrix[,2])
  
  pred_lr=predict(lr.model, newdata = test[,-1], type = 'response')
  pred_log = prediction(pred_lr, test[,1])
  roc_log = performance(pred_log, measure="tpr", x.measure="fpr")
  plot(roc_log, col = "red")
  
  auc1 = performance(pred_log , measure ="auc")
  auc_lr[j]=auc1@y.values[[1]]
}
tpr_lr
pre_lr
auc_lr
meantpr_lr=mean(tpr_lr); meantpr_lr
meanpre_lr=mean(pre_lr); meanpre_lr
meanauc_lr=mean(auc_lr); meanauc_lr

lr.model<- glm( Diabetes_binary ~., data =train,family = binomial)
summary(lr.model)

