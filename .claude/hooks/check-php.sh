#!/bin/sh
# Formats and lints the PHP file the agent just edited.
# Exit 2 sends stderr back to the agent; missing tools are not an error.

command -v php >/dev/null 2>&1 || exit 0
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

file=$(php -r '
    $input = json_decode(stream_get_contents(STDIN), true);
    $path = realpath($input["tool_input"]["file_path"] ?? "");
    $root = realpath(".") . DIRECTORY_SEPARATOR;
    if ($path !== false && strpos($path, $root) === 0) {
        echo str_replace("\\", "/", substr($path, strlen($root)));
    }
')

case "$file" in
    vendor/*) exit 0 ;;
    *.php) ;;
    *) exit 0 ;;
esac

if [ -f vendor/bin/php-cs-fixer ]; then
    output=$(php vendor/bin/php-cs-fixer fix --path-mode=intersection --quiet -- "$file" 2>&1) || {
        printf 'PHP-CS-Fixer failed on %s:\n%s\n' "$file" "$output" >&2
        exit 2
    }
fi

# PHPStan covers src/ only, as in phpstan.neon.dist.
case "$file" in
    src/*) ;;
    *) exit 0 ;;
esac

if [ -f vendor/bin/phpstan ]; then
    output=$(php vendor/bin/phpstan analyse --memory-limit=1G --no-progress --error-format=raw -- "$file" 2>&1) || {
        printf 'PHPStan found errors in %s:\n%s\n' "$file" "$output" >&2
        exit 2
    }
fi
