# Package index

## Config import

- [`read_config()`](https://vari-bbc.github.io/dapR/reference/read_config.md)
  [`validate_config()`](https://vari-bbc.github.io/dapR/reference/read_config.md)
  : Read and validate the config file

## Data import

- [`read_data()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  [`read_proteome_discover()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  [`read_spectronaut()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  : Import proteomics data from Spectronaut and Proteome Discoverer
- [`make_elist()`](https://vari-bbc.github.io/dapR/reference/make_elist.md)
  : Create an EList object from tidy proteomics data

## Data Exploration

- [`count_annotations()`](https://vari-bbc.github.io/dapR/reference/count_annotations.md)
  [`get_annotation_table()`](https://vari-bbc.github.io/dapR/reference/count_annotations.md)
  [`plot_annotations()`](https://vari-bbc.github.io/dapR/reference/count_annotations.md)
  : Count and plot uniquely annotated proteins and peptides
- [`get_median_by_condition()`](https://vari-bbc.github.io/dapR/reference/get_median_by_condition.md)
  [`plot_median_by_condition()`](https://vari-bbc.github.io/dapR/reference/get_median_by_condition.md)
  : Get and plot abundances by condition and peptide or protein

### PCA

- [`get_pca()`](https://vari-bbc.github.io/dapR/reference/pca.md)
  [`plot_pca()`](https://vari-bbc.github.io/dapR/reference/pca.md) : Get
  and plot PCA of the dataset

## QC

- [`filter_blanks()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  [`get_blank_drop_table()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  [`drop_blank_filtered()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  : Identify and filter intensities below blank levels

- [`filter_zv_sparse()`](https://vari-bbc.github.io/dapR/reference/filter_zv_sparse.md)
  [`get_zero_var_rows()`](https://vari-bbc.github.io/dapR/reference/filter_zv_sparse.md)
  [`filter_zero_var()`](https://vari-bbc.github.io/dapR/reference/filter_zv_sparse.md)
  [`get_sparse_rows()`](https://vari-bbc.github.io/dapR/reference/filter_zv_sparse.md)
  [`filter_sparse()`](https://vari-bbc.github.io/dapR/reference/filter_zv_sparse.md)
  :

  Identify and filter `EList` object for zero variance and sparse
  peptides

## Modelling

- [`get_dpc()`](https://vari-bbc.github.io/dapR/reference/get_dpc.md) :
  Get the Detection Probability Curve, with a progress indicator
- [`get_diff_abundance()`](https://vari-bbc.github.io/dapR/reference/get_diff_abundance.md)
  : Get differentially abundant proteins
- [`annotate_results()`](https://vari-bbc.github.io/dapR/reference/annotate_results.md)
  : Annotate the differentially abundant proteins with their gene names,
  fold change, and 2nd-gen p-values

## Plotting

- [`plot_abundance_heatmap()`](https://vari-bbc.github.io/dapR/reference/plot_abundance_heatmap.md)
  : Plot peptide abundance
- [`plot_volcano()`](https://vari-bbc.github.io/dapR/reference/plot_volcano.md)
  [`volcano_plotter()`](https://vari-bbc.github.io/dapR/reference/plot_volcano.md)
  [`get_volcano_data()`](https://vari-bbc.github.io/dapR/reference/plot_volcano.md)
  [`annotate_sig()`](https://vari-bbc.github.io/dapR/reference/plot_volcano.md)
  : Plot differential abundance volcanoes
- [`get_annotation_colors()`](https://vari-bbc.github.io/dapR/reference/get_annotation_colors.md)
  : Get plot colors for experimental groups with a separate color for
  blanks
