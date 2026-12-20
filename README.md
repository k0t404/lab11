# Лабораторная работа № 1. Системные вызовы GNU grep

С помощью `strace` прослеживаем, как `grep` открывает файл, читает его и выводит найденные строки. В [отчёте](report.pdf) разобраны три сценария поиска и системные вызовы из лабораторных работ № 2–8.

## Как повторить эксперимент

Для работы нужны Linux, GNU grep и strace. Проверено в Ubuntu 24.04 под WSL 2 с GNU grep 3.11 и strace 6.8.

Выполните команды в пустой папке.

```bash
export LC_ALL=C
printf 'INFO ready\nERROR disk\nINFO retry\nERROR timeout\n' > events.log
strace -o grep.trace /usr/bin/grep -n ERROR events.log > matches.txt
strace -c -o grep.sum /usr/bin/grep -n ERROR events.log > check.txt
cmp matches.txt check.txt
cat matches.txt
```

Если результаты совпали, `cmp` ничего не выводит. Ключ `-n` у `grep` добавляет номера строк.

```text
2:ERROR disk
4:ERROR timeout
```

## Как читать журнал

В `grep.trace` найдите строку `openat` с именем `events.log`. Возвращённое число — дескриптор файла. По нему можно проследить вызовы `read` и `close`. Вызов `write(1, ...)` записывает результат в стандартный вывод, перенаправленный в `matches.txt`.

Файл `grep.sum` содержит сводку по всем вызовам, включая загрузку библиотек. В контрольном запуске из шести вызовов `read` к `events.log` относились только два. Первый прочитал 47 байт, второй вернул 0 в конце файла.

## Коды завершения

После каждой команды `grep` выполните `echo $?`, чтобы увидеть код завершения.

| Команда | Результат | Код |
| --- | --- | --- |
| `grep -n ERROR events.log` | Найдены строки 2 и 4 | `0` |
| `grep -n DEBUG events.log` | Совпадений нет | `1` |
| `grep -n ERROR absent.log` | Файл отсутствует | `2` |
