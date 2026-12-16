// Copyright (c) the nf-core community under an open-source MIT license.
// See https://github.com/nf-core/modules for full license, file patching instructions and upstream contributing.

process PYPGX_COMPUTECONTROLSTATISTICS {
    tag "$meta.id"
    label 'process_single'

    conda "${moduleDir}/environment.yml"
    container "${workflow.containerEngine in ['singularity', 'apptainer'] && !task.ext.singularity_pull_docker_container
        ? 'https://community-cr-prod.seqera.io/docker/registry/v2/blobs/sha256/69/69c93f6b3ad29843ef4890cb460726b4fa2945143044050da298a25b5b38ceef/data'
        : 'community.wave.seqera.io/library/pypgx_numpy_pandas_python_pruned:349ca263ce922ddd'}"

    input:
    tuple val(meta), path(bam), path(bai)
    val(control_gene)

    output:
    tuple val(meta), path('*.zip'), emit: control_stats
    tuple val("${task.process}"), val('pypgx'), eval('pypgx -v 2>&1 | grep -oE "[0-9]+\\.[0-9]+\\.[0-9]+" | head -1'), emit: versions_pypgx, topic: versions

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: ''
    def prefix = task.ext.prefix ?: "${meta.id}"
    def control = "${control_gene}"  ?: "VDR"

    """
    pypgx compute-control-statistics \\
        ${args} \\
        ${control} \\
        ${prefix}_${control}.zip \\
        $bam
    """

    stub:
    def prefix = task.ext.prefix ?: "${meta.id}"
    def control = "${control_gene}"  ?: "VDR"
    """
    # zip program unavailable in container
    python -c 'import zipfile; zipfile.ZipFile("${prefix}_${control}.zip", "w").close()'
    """
}
