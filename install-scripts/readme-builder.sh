#!/bin/bash

## Build README.md based on script contents.
##
# Set script name for help output.
myname=$(basename "$0")
readonly myname

# Save current directory.
readonly mydir=$PWD

NOOP=false
NOSUB=false
VERBOSE=false

usage() {
  cat <<EO_USAGE

Usage: $myname [OPTIONS]

Builds ./README.md from scripts self-documentation, and updates ../README.md.

Looks for executable files in current directory and recreates local README.md:
- If pre_README is present, its contents will start the new 'README.md'.
- Create a section 'Contents' listing all the scripts linking to full help.
- Create a section 'Scripts with --help output'.
- Create a section 'Scripts self documented with double hashes'.
- Within each section, each script is a sub-section whose header will link to
  the file followed by help output/documentation.
- If post_README is present, its contents will close the new 'README.md'.

If ../README.md exists it will be scanned for lines matching, where DIRNAME is
the name of the current directory in upper case:
  <!-- DIRNAME-TOC-Start -->
  <!-- DIRNAME-TOC-End -->
If Start is found before End, the lines between will be replaced by the
local 'Contents' section, adjusting links to reference the local README.md.

Will repeat the process for one-level of sub-directories repeating for each
(does not recurse), unless the --nosub option is set, and skipping dirs with
'.rebuild-readme-ignore' found inside.

OPTIONS:

  -v, --verbose  Be chatty while working, helpful when debugging.
                 Current: ${VERBOSE}

  -N, --nosub    Do not perform the same work in subdirectories.

  -n, --noop     Write to README.md.log files for previewing.
                 Current: ${NOOP}

  -h, --help     Show this message and exit.

EO_USAGE
  exit 0
}

exit_err() { echo -e "$@" 1>&2 ; exit 1 ; }
verbose()  { $VERBOSE && echo -e "$@" 1>&2 ; }
dump_list_sorted() {
  (( $# == 0 )) && return 0
  printf -- '- %s\n' "$@" | sort -V
}

while (( $# > 0 )); do
  ARG=$1 ; shift
  case "$ARG" in
    *=* ) ARGV=${ARG#*=} ; myshift=':'     ;;
-   ) ARGV=${1:-}    ; myshift='shift' ;;
  esac
  case "$ARG" in
    -N | --nosub   ) NOSUB=true                   ;;
    -n | --noop    ) NOOP=true                    ;;
    -v | --verbose ) VERBOSE=true                 ;;
    -h | --help    ) usage                        ;;
-              ) exit_err "Unknown arg: $ARG" ;;
  esac
done

case "$NOOP" in
  true ) README='README.md.log' ;;
  *    ) README='README.md'     ;;
esac

cd "${mydir}" || exit_err "Failed to cd to ${mydir}"

SUBDIRS=()
if ! $NOSUB ; then
  while IFS= read -r subdir ; do
    [ -e "${subdir}/.rebuild-readme-ignore" ] && continue
    SUBDIRS+=( "${subdir%/}" )
  done < <( ls -1d */ 2> /dev/null)
  (( ${#SUBDIRS[@]} == 0 )) \
  || verbose "Will process subdirs:\n$(dump_list_sorted "${SUBDIRS[@]}")"
fi

# Triple ticks var and markdown safe header link function for use in process_dir:
ttt='```'
headerlink() {
  local inbound safe
  inbound=${1}
  safe=$(sed \
    -e 's/[^a-zA-Z0-9 _-]//g' \
    -e 's/ /-/g'              \
    -e 's/-\+/-/g'            \
    -e 's/^-//'               \
    -e 's/-$//' <<<"${inbound,,}"
  )
  echo "* [${inbound}](#$safe) - ${short_desc[$inbound]}"
}

run_help_bounded() {
  local script="$1"
  if command -v timeout >/dev/null 2>&1; then
    timeout -k 2 5 "./${script}" --help < /dev/null 2>/dev/null
  else
    "./${script}" --help < /dev/null 2>/dev/null
  fi
}

process_dir() {
  # Process current directory to recreate ./README.md and update ../README.md if it exists.
  local -a help_providing_scripts
  local -a self_doc_dbl_hash
  local -A short_desc

  local prefix
  if [ -n "${1:-}" ]
    then prefix="${1}: "
    else prefix=''
  fi

  verbose "${prefix}--- Starting identification of scripts ---"

  mapfile -t help_providing_scripts < <(
    find . -maxdepth 1 -type f -executable ! -name '.*' ! -name '*.md' -printf '%f\0' \
    | xargs -0 -r grep -l -E '(--help|argparse|ArgumentParser)' -- \
    | sort -V
  )
  verbose "${prefix}Help providing scripts:\n$(dump_list_sorted "${help_providing_scripts[@]}")"

  mapfile -t self_doc_dbl_hash < <(
    find . -maxdepth 1 -type f -executable ! -name '.*' ! -name '*.md' -printf '%f\0' \
    | xargs -0 -r grep '^##' -l -- \
    | sort -V
  )
  verbose "${prefix}Self documenting with double hash (##) scripts:\n$(dump_list_sorted "${self_doc_dbl_hash[@]}")"

  # Remove scripts already listed in help_providing_scripts to avoid duplicates.
  verbose "${prefix}Check if help providing scripts are duplicated in self document scripts list..."
  local item_removed=false
  local s sddh hps
  for ((s=0; s<${#self_doc_dbl_hash[@]}; s++)) ; do
    sddh=${self_doc_dbl_hash[$s]}
    verbose "${prefix}... checking ${sddh} ..."
    for hps in "${help_providing_scripts[@]}" ; do
      if [ "${sddh}" == "${hps}" ] ; then
        verbose "${prefix}... removing ${sddh} from self documenting scripts."
        self_doc_dbl_hash[s]=''
        item_removed=true
        break
      fi
    done
  done
  if $item_removed ; then
    mapfile -t self_doc_dbl_hash < <(
      printf '%s\n' "${self_doc_dbl_hash[@]}" | grep -v '^$'
    )
    verbose "${prefix}Scrubbed self documenting with double hash (##) scripts:\n$(dump_list_sorted "${self_doc_dbl_hash[@]}")"
  fi

  if (( ${#help_providing_scripts[@]} == 0 )) \
  && (( ${#self_doc_dbl_hash[@]} == 0 )) ; then
    verbose "${prefix}No scripts found to document, skipping work."
    return
  fi
     

  verbose "${prefix}Collecting basic info for each script..."

  verbose "${prefix}Help providing scripts ..."
  local x this_script this_short help_output
  for ((x=0; x<${#help_providing_scripts[@]}; x++)) ; do
    this_script=${help_providing_scripts[$x]}
    this_short=$(
    run_help_bounded "$this_script" \
      | grep -A10 '^[uU]sage:' \
      | grep -v -e '^[uU]sage:' -e '^[[:space:]]' -e '^$' \
      | head -n1
    )
    verbose "${prefix}... ${this_script} got: ${this_short}"
    short_desc[$this_script]=$this_short
  done

  verbose "${prefix}Self documenting with double hash scripts ..."
  for ((x=0; x<${#self_doc_dbl_hash[@]}; x++)) ; do
    this_script=${self_doc_dbl_hash[$x]}
    this_short=$(grep '^##' "${this_script}" | head -n1 | cut -d' ' -f2-)
    verbose "${prefix}... ${this_script} got: ${this_short}"
    short_desc[$this_script]=$this_short
  done

  verbose ''
  verbose "${prefix}--- Starting build of README.md ---"
  {
    if [ -e 'pre_README' ] ; then
      verbose "${prefix}Found and using pre_README"
      cat pre_README
      echo
    fi
    verbose '${prefix}Building TOC ...'
    echo "## Contents"
    echo '<!-- TOC-Start -->'
    {
      for ((x=0; x<${#help_providing_scripts[@]}; x++)) ; do
        headerlink "${help_providing_scripts[$x]}"
      done
      for ((x=0; x<${#self_doc_dbl_hash[@]}; x++)) ; do
        headerlink "${self_doc_dbl_hash[$x]}"
      done
    } | sort -V
    echo '<!-- TOC-End -->'
    echo -e "\n---\n"
    verbose "${prefix}- working through help providing scripts ..."
    if (( ${#help_providing_scripts[@]} == 0 )) ; then
      verbose "${prefix}None found, skipping"
    else
      echo '## Scripts with --help output'
      homedir=~
      for ((x=0; x<${#help_providing_scripts[@]}; x++)) ; do
        this_script=${help_providing_scripts[$x]}
        verbose "${prefix}... ${this_script}"
        help_output=$(run_help_bounded "$this_script")
        echo
        echo "### [${this_script}]($this_script)"
        echo "${ttt}"
        if [ -z "${help_output}" ]
          then echo '(fail to get --help output)'
          else echo "$help_output" | sed -e :a -e '/./,$!d;/^\n*$/{$d;N;};/\n$/ba'
        fi
        echo "${ttt}"
      done | sed "s,${homedir},YOUR_HOMEDIR,g"
    fi

    echo -e "\n---\n"

    verbose "${prefix}- working through self documenting with double hash (##) scripts ..."
    if (( ${#self_doc_dbl_hash[@]} == 0 )) ; then
      verbose "${prefix}None found, skipping"
    else
      echo '## Scripts self documented with double hashes'
      for ((x=0; x<${#self_doc_dbl_hash[@]}; x++)) ; do
        this_script=${self_doc_dbl_hash[$x]}
        verbose "${prefix}... ${this_script}"
        help_output=$(
          sed -nE '/^##/!d ; s/^##$// ; s/^## // ; p' "${this_script}" \
        )
        echo
        echo "### [${this_script}]($this_script)"
        echo "${ttt}"
        if [ -z "${help_output}" ]
          then echo '(fail to get self documentation)'
          else echo "$help_output" | sed -e :a -e '/./,$!d;/^\n*$/{$d;N;};/\n$/ba'
        fi
        echo "${ttt}"
      done
    fi
    if [ -e 'post_README' ] ; then
      verbose "${prefix}Found and using post_README"
      cat post_README
      echo
    fi
  } > "$README"

  local parent_src='../README.md'
  local parent_dst="../${README}"
  [ ! -e "$parent_src" ] && return

  if [[ "$README" != 'README.md' && ! -e "$parent_dst" ]]; then
    cp "$parent_src" "$parent_dst"
  fi

  # Check if section for this dir exists in target parent README, correctly formatted.
  local currdir="${PWD##*/}"
  currdir="${currdir^^}"
  local start_tag="<!-- ${currdir}-TOC-Start -->"
  local close_tag="<!-- ${currdir}-TOC-End -->"
  if awk -v s="$start_tag" -v e="$close_tag" '
    $0 == s && !seen_start { seen_start = 1; next }
    seen_start && $0 == e   { seen_end   = 1; exit }
    END { exit !(seen_start && seen_end) }
  ' "$parent_dst" ; then
    verbose "${prefix}Found ${parent_dst} with start and end tags"
  else
    verbose "${prefix}${parent_dst} is missing '${currdir}-TOC' tags, skipping."
    return
  fi

  # Create temp files to work with.
  local toc_file out_file
  toc_file="$(mktemp)"
  out_file="$(mktemp)"
  trap 'rm -f "$toc_file" "$out_file"' RETURN

  # Capture TOC content from ./$README into toc_file.
  awk -v prefix="${PWD##*/}/${README}#" '
    $0 == "<!-- TOC-Start -->" { in_toc = 1; next }
    $0 == "<!-- TOC-End -->"   { exit }
    in_toc {
      gsub(/\(#/, "(" prefix)
      print
    }
  ' "./$README" > "$toc_file"
  verbose "${prefix}Found contents:\n$(cat "$toc_file")"

  # Avoid overwriting source when it is destination when splicing $toc_file via $out_file.
  awk -v start_tag="$start_tag" -v close_tag="$close_tag" -v toc_file="$toc_file" '
    BEGIN {
      while ((getline line < toc_file) > 0) {
        toc_content = (toc_content == "" ? line : toc_content ORS line)
      }
      close(toc_file)
    }
    $0 == start_tag && !in_block {
      print
      if (length(toc_content)) print toc_content
      in_block = 1
      next
    }
    in_block && $0 == close_tag {
      print
      in_block = 0
      next
    }
    !in_block {
      print
    }
  ' "$parent_dst" > "$out_file"

  # Overwrite target parent README with $out_file.
  /bin/mv -f "$out_file" "$parent_dst"
}

# Process ./README.md and any SUBDIRS identified.

verbose ''
verbose "Starting work on ./README.md"
process_dir '(current)'
for subdir in "${SUBDIRS[@]}" ; do
  verbose "Starting work on ./${subdir}/README.md"
  cd "$subdir"
  process_dir "$subdir"
  cd "$mydir"
done
