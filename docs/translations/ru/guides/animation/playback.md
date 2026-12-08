# Playing и Enabled

Поддерживаются присваивания и в нижнем регистре `playing/enabled`, и `Playing/Enabled`.
Свойства опосредованы API узла, поэтому присваивания действуют немедленно.

| Узел | Playing = false | Playing = true | Enabled = false |
| --- | --- | --- | --- |
| Sound | Приостановить источник | Воспроизвести или возобновить | Установить сухое усиление в ноль и отключить отправки эффектов; воспроизведение продолжается |
| Ramp, Animated | Приостановить и сохранить значения | Перезапустить воспроизведение с нулевого времени | Продвигать время, но подавлять запись в цель |

Sound play/pause/stop/seek/tell остаются доступными. Stop освобождает его голос; Playing true
загружает его снова. Enabled true немедленно восстанавливает текущее усиление. Звуковые эффекты и
вывод звука платформы по-прежнему зависят от поддержки устройства и OpenAL. Проверка с пустым аудио
проверяет состояние источника и усиление, но не слышимый вывод и не хвосты эффектов на физическом устройстве.

Animated Ramp play/stop/pause/resume остаются доступными. Явный resume продолжает
прошедшее время; Playing true перезапускает. Enabled true немедленно применяет текущий
сэмпл, если дорожка существует. Он никогда не меняет Enabled/Transparency цели.
Завершение устанавливает Playing false. У статического Ramp нет поля Playing в инспекторе; его
переключатель Enabled отключает применение эффекта градиента или свойства.

```lua
ramp.Playing = true
ramp.Enabled = false -- Timeline continues, target holds its last applied values.
ramp.Enabled = true -- Apply the current timeline sample.
ramp.Playing = false -- Pause.
ramp.Playing = true -- Restart, unlike ramp:resume().
sound.Playing = true
sound.Enabled = false -- Inaudible while the source keeps running.
```

Панели примеров Ramp/Tween и Sound показывают эти переключатели по отдельности.
