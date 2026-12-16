<?php

namespace App\Enums;

enum DisputeParty: string
{
    case Client = 'client';
    case Driver = 'driver';
    case Recipient = 'recipient';
}
