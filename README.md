# Adolescent Perceived Stress Symptom Network (CPSS-14)

[English](#english) | [中文说明](#中文说明)

---

<a id="english"></a>
## Overview (English)

Reproducible R analysis pipeline for modeling the symptom-level network architecture of adolescent perceived stress based on the 14-item Chinese Perceived Stress Scale (**CPSS-14**).

### Analytical Pipeline (`scripts/cpss_network_analysis.R`)

1. **Regularized Network Estimation (`bootnet::estimateNetwork`)**
   - Estimates a sparse Gaussian Graphical Model via `EBICglasso` (LASSO regularization, $\gamma = 0.5$, pairwise missing handling) across the 14 CPSS items.
2. **Node Predictability (`mgm`)**
   - Fits a Mixed Graphical Model ($k = 2$, EBIC regularization, AND-rule) to estimate item-level predictability ($R^2$) explained by neighboring symptoms.
3. **Centrality & Bridge Metrics (`qgraph`, `networktools`)**
   - Computes Expected Influence (**EI**) and 1-step Bridge Expected Influence (**BEI**) across the two theoretical CPSS dimensions: positive coping (`POS`) and negative tension (`NEG`).
4. **Accuracy & Stability (`bootnet`)**
   - Non-parametric bootstrap (`1,000` iterations) for edge-weight 95% confidence intervals and case-dropping bootstrap (`1,000–2,500` iterations) for correlation stability (**CS**) coefficients.
5. **Group Comparison (`NetworkComparisonTest`)**
   - Permutation-based network invariance testing (`1,000` iterations, Holm–Bonferroni correction) comparing global strength and edge-weight structures across subgroups (e.g., gender).

### Repository Structure

- `scripts/cpss_network_analysis.R` — Complete R workflow for estimation, predictability, centrality, bootstrap stability, and permutation testing.
- `LICENSE` — MIT License.

### Dependencies & Usage

- **R (>= 4.3.1)**: `qgraph`, `bootnet`, `mgm`, `networktools`, `NetworkComparisonTest`, `corpcor`, `IsingFit`, `ggplot2`, `dplyr`, `magrittr`
- Prepare a clean participant-level CPSS-14 `data.frame` (`original_data`) matching the column layout documented in [`scripts/cpss_network_analysis.R`](scripts/cpss_network_analysis.R), then execute:
  ```r
  source("scripts/cpss_network_analysis.R")
  ```

---

<a id="中文说明"></a>
## 中文说明

本项目提供基于中文版 14 项感知压力量表（**CPSS-14**）的**症状网络分析可复现 R 代码流程**。

### 核心分析模块

- **网络估计**：基于 `EBICglasso`（$\gamma = 0.5$）拟合正则化高斯图模型。
- **节点可预测性**：基于 `mgm` 混合图模型评估症状方差的邻域解释比例（$R^2$）。
- **中心性与桥接指标**：计算预期影响（EI）与跨正/负性维度的 1-step 桥预期影响（BEI）。
- **精度与稳定性检验**：通过 `bootnet` 非参数及抽样删失 Bootstrap 计算边权置信区间与 CS 稳定性系数。
- **组间比较**：采用 `NetworkComparisonTest`（NCT，1,000 次置换）检验跨群体网络全局强度与边结构不变性。
