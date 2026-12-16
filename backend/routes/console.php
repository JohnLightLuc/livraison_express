<?php

use App\Models\OtpCode;
use Illuminate\Support\Facades\Schedule;

Schedule::command('express:block-expired-drivers')->dailyAt('00:05');
Schedule::command('model:prune', ['--model' => [OtpCode::class]])->daily();
