# Package index

## Config import

- [`read_config()`](https://vari-bbc.github.io/dapR/reference/read_config.md)
  : Read and validate the config file
- [`validate_config()`](https://vari-bbc.github.io/dapR/reference/validate_config.md)
  : Validate a config

## Data import

- [`read_data()`](https://vari-bbc.github.io/dapR/reference/read_data.md)
  : Import proteomics data
- [`read_spectronaut()`](https://vari-bbc.github.io/dapR/reference/read_spectronaut.md)
  : Read data from Spectronaut
- [`read_proteome_discover()`](https://vari-bbc.github.io/dapR/reference/read_proteome_discover.md)
  : Read data from Proteome Discover
- [`make_elist()`](https://vari-bbc.github.io/dapR/reference/make_elist.md)
  : Create an EList object from tidy proteomics data

## QC

- [`filter_blanks()`](https://vari-bbc.github.io/dapR/reference/filter_blanks.md)
  : Blank filter data by batch

- [`get_blank_drop_table()`](https://vari-bbc.github.io/dapR/reference/get_blank_drop_table.md)
  : Identify data that falls under the provided threshold by batch
  across batches

- [`drop_blank_filtered()`](https://vari-bbc.github.io/dapR/reference/drop_blank_filtered.md)
  :

  Drop data that fails to meet the blank fold change threshold as found
  by
  [`get_blank_drop_table()`](https://vari-bbc.github.io/dapR/reference/get_blank_drop_table.md)

- [`get_zero_var_rows()`](https://vari-bbc.github.io/dapR/reference/get_zero_var_rows.md)
  : Identify rows with zero variance

- [`filter_zero_var()`](https://vari-bbc.github.io/dapR/reference/filter_zero_var.md)
  : Filter elist object for zero variance peptides

- [`count_annotations()`](https://vari-bbc.github.io/dapR/reference/count_annotations.md)
  : Count uniquely annotated proteins and peptides

- [`get_annotation_table()`](https://vari-bbc.github.io/dapR/reference/get_annotation_table.md)
  : Get counts table of all proteins and unique and non-unique peptides

- [`plot_annotations()`](https://vari-bbc.github.io/dapR/reference/plot_annotations.md)
  : Plot uniquely annotated features

- [`get_median_by_condition()`](https://vari-bbc.github.io/dapR/reference/get_median_by_condition.md)
  : Get abundances by condition and peptide or protein

- [`plot_median_by_condition()`](https://vari-bbc.github.io/dapR/reference/plot_median_by_condition.md)
  : Plot abundances by condition and peptide or protein

### PCA

- [`get_pca()`](https://vari-bbc.github.io/dapR/reference/get_pca.md) :
  Get PCA of the dataset
- [`plot_pca()`](https://vari-bbc.github.io/dapR/reference/plot_pca.md)
  : Plot PCA

## Modelling

- [`get_dpc()`](https://vari-bbc.github.io/dapR/reference/get_dpc.md) :
  Get the Detection Probability Curve, with a progress indicator
- [`get_diff_abundance()`](https://vari-bbc.github.io/dapR/reference/get_diff_abundance.md)
  : Get differentially abundant proteins
- [`annotate_results()`](https://vari-bbc.github.io/dapR/reference/annotate_results.md)
  : Annotate the differentially abundant proteins with their gene names,
  fold change, and 2nd-gen p-values
- [`annotate_sig()`](https://vari-bbc.github.io/dapR/reference/annotate_sig.md)
  : Helper to annotate change direction and significance for FDR and
  SGPV

## Plotting

- [`get_volcano_data()`](https://vari-bbc.github.io/dapR/reference/get_volcano_data.md)
  : Produce volcano plot data for a single contrast
- [`plot_abundance_heatmap()`](https://vari-bbc.github.io/dapR/reference/plot_abundance_heatmap.md)
  : Plot peptide abundance
- [`plot_volcano()`](https://vari-bbc.github.io/dapR/reference/plot_volcano.md)
  : Plot volcano for a single contrast
- [`plot_all_volcanoes()`](https://vari-bbc.github.io/dapR/reference/plot_all_volcanoes.md)
  : Plot volcanoes for all input contrasts
- [`get_annotation_colors()`](https://vari-bbc.github.io/dapR/reference/get_annotation_colors.md)
  : Get plot colors for experimental groups with a separate color for
  blanks
- [`volcano_plotter()`](https://vari-bbc.github.io/dapR/reference/volcano_plotter.md)
  : Volcano plotter
