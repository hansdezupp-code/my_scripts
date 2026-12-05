# Получаем список всех сохранённых профилей Wi-Fi
$profiles = netsh wlan show profiles | Select-String -Pattern ':\s*(.*)' | ForEach-Object { $_.Matches.Groups[1].Value.Trim() }

# Создаём пустой массив для результатов
$results = @()

# Перебираем каждый профиль и получаем его пароль
foreach ($name in $profiles) {
    # Пропускаем пустые строки и служебные заголовки
    if ($name -and $name -notmatch 'Профили|Пользовател|Групповой') {
        $detail = netsh wlan show profile name="$name" key=clear
        $passwordLine = $detail | Select-String "Содержимое ключа|Key Content"
        
        if ($passwordLine) {
            # Извлекаем пароль после двоеточия
            $password = ($passwordLine -split ':', 2)[1].Trim()
        } else {
            $password = "Нет пароля (открытая сеть или нет прав)"
        }
        
        # Добавляем результат в массив
        $results += [PSCustomObject]@{
            'Сеть' = $name
            'Пароль' = $password
        }
    }
}

# Выводим результат в виде красивой таблицы
$results | Format-Table -AutoSize

# (Опционально) Сохраняем в файл на рабочем столе
$results | Out-File "$env:USERPROFILE\Desktop\wifi_passwords.txt" -Encoding UTF8
