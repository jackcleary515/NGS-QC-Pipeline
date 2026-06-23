configfile: "config.yaml"


import os

def get_samples():
    accessions_list = []
    if os.path.exists("accessions.txt"):
        for line in open("accessions.txt"):
            clean_line = line.strip()
            if clean_line:
                accessions_list.append(clean_line)
    return accessions_list

SAMPLES = get_samples()

rule all:
    input:   
        "qc/raw/multiqc_raw.html",
        "qc/trimmed/multiqc_trimmed.html"

rule download_accessions:
    output: "accessions.txt"
    params:
        project_id = config["project_id"],
        email = config["email"]
    shell:
       "esearch -db sra -query {params.project_id} | efetch -format runinfo | cut -d',' -f1 | grep '^SRR' > {output}"


rule download_fastq:
    input: "accessions.txt"
    output:
        r1 = "raw/{sample}_1.fastq.gz",
        r2 = "raw/{sample}_2.fastq.gz"    
    threads: 4
    shell:
        """
        mkdir -p raw/
        fasterq-dump {wildcards.sample} \
            --outdir raw/ \
            --split-files \
            --threads {threads}
        gzip raw/{wildcards.sample}_1.fastq
        gzip raw/{wildcards.sample}_2.fastq
        """

rule fastqc_raw:
    input:
        r1 = "raw/{sample}_1.fastq.gz",
        r2 = "raw/{sample}_2.fastq.gz"
    output:
        "qc/raw/{sample}_1_fastqc.zip",
        "qc/raw/{sample}_2_fastqc.zip"
    threads: 2
    shell:
        "mkdir -p qc/raw/ && fastqc {input.r1} {input.r2} -o qc/raw/ -t {threads}"


rule multiqc_raw:
    input:
        expand("qc/raw/{sample}_1_fastqc.zip", sample=SAMPLES)
    output:
        "qc/raw/multiqc_raw.html"
    shell:
        "multiqc qc/raw/ -o qc/raw/ -n multiqc_raw --force"

rule bbduk_trim:
    input:
        r1 = "raw/{sample}_1.fastq.gz",
        r2 = "raw/{sample}_2.fastq.gz"
    output:
        r1 = "trimmed/{sample}_1.fastq.gz",
        r2 = "trimmed/{sample}_2.fastq.gz",
        stats = "trimmed/{sample}_stats.txt"
    params:
        adapters=config["adapters"]
    threads: 4
    shell:
        """
        mkdir -p trimmed/ 
        bbduk.sh in1={input.r1} in2={input.r2} \
        out1={output.r1} out2={output.r2} \
        ref={params.adapters} \
        ktrim=r k=23 mink=11 hdist=1 \
        qtrim=rl trimq=20 minlen=36 \
        threads={threads} stats={output.stats}
        """

rule trimmed_fastqc:
    input:
        r1 = "trimmed/{sample}_1.fastq.gz",
        r2 = "trimmed/{sample}_2.fastq.gz"
    output:
        "qc/trimmed/{sample}_1_fastqc.zip",
        "qc/trimmed/{sample}_2_fastqc.zip"
    threads: 2
    shell:
        """
        mkdir -p qc/trimmed && fastqc {input.r1} {input.r2} -o qc/trimmed/ -t {threads}
        """

rule trimmed_multiqc:
    input:
        expand("qc/trimmed/{sample}_1_fastqc.zip", sample=SAMPLES),
        expand("qc/trimmed/{sample}_2_fastqc.zip", sample=SAMPLES)
    output:
        "qc/trimmed/multiqc_trimmed.html"
    shell:
        "multiqc qc/trimmed -o qc/trimmed/ -n multiqc_trimmed --force"






