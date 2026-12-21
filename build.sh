#!/bin/bash
# Compile chaque .tex d'une unité en version élève et enseignante, puis crée le zip de l'unité.
# Usage : ./build.sh unite1      (ou ./build.sh pour toutes les unités)
set -e
units=${1:-$(ls -d unite*/ | tr -d /)}
for U in $units; do
  OUT=pdf/$U; mkdir -p $OUT build dist
  for f in $U/*.tex; do
    b=$(basename $f .tex)          # ex. 1.1_notes
    num=${b%%_*}; kind=${b#*_}
    case $kind in notes) T="Notes_de_cours";; devoir) T="Devoir";; revision) T="Revision";; labo) T="Laboratoire";; *) continue;; esac
    for v in eleve enseignante; do
      job="SPH4U_${num}_${T}_${v}"
      if [ $v = enseignante ]; then src="\def\ENSEIGNANT{}\input{$f}"; else src="\input{$f}"; fi
      for i in 1 2; do
        TEXINPUTS=.:./$U: xelatex -interaction=nonstopmode -halt-on-error -output-directory=build -jobname="$job" "$src" > build/$job.out 2>&1 \
          || { echo "ERREUR dans $f ($v)"; tail -30 build/$job.log; exit 1; }
      done
      cp build/$job.pdf $OUT/
    done
  done
  n=${U#unite}
  rm -f dist/SPH4U_Unite$n.zip
  (cd $OUT && zip -q ../../dist/SPH4U_Unite$n.zip *.pdf)
  echo "$U : $(ls $OUT | wc -l) PDF, dist/SPH4U_Unite$n.zip"
done

# Zip du cours complet : toutes les unités (un dossier par unité) + le plan de cours
zip -q -FS -r dist/SPH4U_Cours_complet.zip pdf/unite* $(ls plan-de-cours/*.pdf 2>/dev/null)
echo "Cours complet : dist/SPH4U_Cours_complet.zip"
