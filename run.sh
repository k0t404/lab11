#!/bin/sh
set -eu
export LC_ALL=C

if ! command -v strace >/dev/null 2>&1; then
    echo 'Не найден strace. В Ubuntu выполните sudo apt install strace' >&2
    exit 1
fi

cd "$(dirname "$0")"
mkdir -p results
cd results

printf 'INFO ready\nERROR disk\nINFO retry\nERROR timeout\n' > events.log

run_search() {
    pattern=$1
    file=$2
    log=$3
    output=$4
    expected=$5
    status=0
    strace -o "$log.trace" grep -n "$pattern" "$file" > "$output" 2> "$log.err" || status=$?
    printf '\n$ grep -n %s %s\n' "$pattern" "$file"
    cat "$output" "$log.err"
    printf 'Код завершения %d, системных вызовов %s\n' "$status" "$(grep -c '^[[:alnum:]_]*(' "$log.trace")"
    if [ "$status" -ne "$expected" ]; then
        printf 'Ожидался код %d\n' "$expected" >&2
        exit 1
    fi
}

run_search ERROR events.log grep matches.txt 0
run_search DEBUG events.log empty empty.txt 1
run_search ERROR absent.log absent absent.txt 2

strace -c -o grep.sum grep -n ERROR events.log > check.txt
cmp matches.txt check.txt
printf '2:ERROR disk\n4:ERROR timeout\n' | cmp - matches.txt
if [ -s empty.txt ] || [ -s empty.err ] || [ -s absent.txt ] ||
   ! grep -q 'No such file or directory' absent.err; then
    echo 'Вывод grep отличается от ожидаемого' >&2
    exit 1
fi

printf '\nЧтение events.log и запись результата\n'
sed -n '/^openat(.*"events.log"/,$p' grep.trace

printf '\nСводка системных вызовов для успешного поиска\n'
cat grep.sum
printf '\nВсе три проверки пройдены. Журналы сохранены в %s\n' "$PWD"
