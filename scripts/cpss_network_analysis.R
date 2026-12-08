# ==============================================================================
# Adolescent Perceived Stress Symptom Network Analysis (CPSS-14)
# Pipeline: EBICglasso GGM -> MGM Predictability -> EI & BEI Centrality ->
#           Bootstrap Accuracy/Stability -> Gender NetworkComparisonTest (NCT)
# ==============================================================================

library(qgraph)
library(corpcor)
library(ggplot2)
library(bootnet)
library(NetworkComparisonTest)
library(networktools)
library(IsingFit)
library(mgm)
library(magrittr)
library(dplyr)

# ------------------------------------------------------------------------------
# 1. Input Data Preparation
# Expected input: `original_data` data.frame containing:
#   - Gender column (col 3: 1 = Men, 2 = Women)
#   - CPSS-14 item columns (cols 16:29)
# ------------------------------------------------------------------------------
# original_data <- read.csv("data/cpss_clean.csv")

data_cpss <- original_data[, 16:29]
data_gender <- original_data %>%
  dplyr::select(gender = 3, 16:29)

data_men <- data_gender %>%
  dplyr::filter(gender == 1) %>%
  dplyr::select(-gender)

data_women <- data_gender %>%
  dplyr::filter(gender == 2) %>%
  dplyr::select(-gender)

# Two theoretical communities in CPSS-14:
#   POS (Positive coping / perceived control): items 4, 5, 6, 7, 9, 10, 13
#   NEG (Negative tension / loss of control): items 1, 2, 3, 8, 11, 12, 14
communities_cpss <- list(
  NEG = c(1, 2, 3, 8, 11, 12, 14),
  POS = c(4, 5, 6, 7, 9, 10, 13)
)

node_labels_cpss <- paste0("CPSS", 1:14)
node_labels_comm <- c(
  "NEG1", "NEG2", "NEG3", "POS1", "POS2", "POS3", "POS4",
  "NEG4", "POS5", "POS6", "NEG5", "NEG6", "POS7", "NEG7"
)

# ------------------------------------------------------------------------------
# 2. Regularized Partial Correlation Network Estimation (EBICglasso)
# ------------------------------------------------------------------------------
network_all <- estimateNetwork(
  data_cpss,
  default = "EBICglasso",
  corMethod = "cor",
  tuning = 0.5,
  threshold = FALSE,
  missing = "pairwise"
)

network_men <- estimateNetwork(
  data_men,
  default = "EBICglasso",
  corMethod = "cor",
  tuning = 0.5,
  threshold = FALSE,
  missing = "pairwise"
)

network_women <- estimateNetwork(
  data_women,
  default = "EBICglasso",
  corMethod = "cor",
  tuning = 0.5,
  threshold = FALSE,
  missing = "pairwise"
)

# ------------------------------------------------------------------------------
# 3. Node Predictability via Mixed Graphical Model (MGM)
# ------------------------------------------------------------------------------
set.seed(1)
type_vec <- rep("g", 14)
level_vec <- rep(1, 14)
mat_cpss <- as.matrix.data.frame(data_cpss)

fit_mgm <- mgm(
  data = mat_cpss,
  type = type_vec,
  level = level_vec,
  k = 2,
  lambdaSel = "EBIC",
  lambdaFolds = 100,
  ruleReg = "AND"
)

pred_mgm <- predict(
  object = fit_mgm,
  data = mat_cpss,
  errorCon = c("RMSE", "R2"),
  errorCat = c("CC", "nCC")
)
node_r2 <- pred_mgm$errors[1:14, 3]

# Plot Figure 1: Overall symptom network with predictability rings
qgraph(
  network_all$graph,
  layout = "spring",
  posCol = "blue",
  negCol = "red",
  fade = TRUE,
  pie = node_r2,
  labels = node_labels_cpss,
  vsize = 8,
  label.cex = 1.0,
  legend = FALSE
)

# Plot Figure 2: Dual-community network (POS vs. NEG)
qgraph(
  network_all$graph,
  layout = "spring",
  groups = communities_cpss,
  color = c("#F46D90", "#BCC2D7"),
  pie = node_r2,
  labels = node_labels_comm,
  vsize = 8,
  label.cex = 1.1,
  legend = FALSE
)

# ------------------------------------------------------------------------------
# 4. Centrality (Expected Influence) & Bridge Expected Influence (1-step BEI)
# ------------------------------------------------------------------------------
centralityPlot(
  network_all,
  include = "ExpectedInfluence",
  orderBy = "ExpectedInfluence",
  labels = node_labels_cpss
)

bridge_res <- networktools::bridge(
  qgraph(network_all$graph, DoNotPlot = TRUE),
  communities = communities_cpss,
  useCommunities = "all"
)

# ------------------------------------------------------------------------------
# 5. Network Accuracy & Stability (bootnet)
# ------------------------------------------------------------------------------
set.seed(1)
boot_nonparam <- bootnet(
  network_all,
  statistics = c("edge", "expectedInfluence"),
  nBoots = 1000,
  nCores = 4
)

boot_case_ei <- bootnet(
  network_all,
  statistics = c("expectedInfluence"),
  nBoots = 2500,
  nCores = 4,
  type = "case"
)

boot_case_bei <- bootnet(
  network_all,
  statistics = c("bridgeExpectedInfluence"),
  nBoots = 1000,
  nCores = 4,
  type = "case",
  communities = communities_cpss
)

corStability(boot_case_ei)
corStability(boot_case_bei)

# ------------------------------------------------------------------------------
# 6. Cross-Gender Network Comparison Test (NCT, 1,000 permutations)
# ------------------------------------------------------------------------------
set.seed(1)
nct_gender <- NCT(
  network_men,
  network_women,
  it = 1000,
  test.edges = TRUE,
  p.adjust.methods = "holm"
)
summary(nct_gender)

centralityPlot(
  list(Men = network_men, Women = network_women),
  include = c("ExpectedInfluence", "Closeness", "Betweenness"),
  orderBy = "ExpectedInfluence",
  scale = "z-scores",
  labels = node_labels_cpss
)
