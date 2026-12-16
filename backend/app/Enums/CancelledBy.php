<?php

namespace App\Enums;

enum CancelledBy: string
{
    case Client = 'client';
    case Driver = 'driver';
    case Expiration = 'expiration';
}
