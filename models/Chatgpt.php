<?php

require __DIR__ . '/../vendor/autoload.php';
require_once("../Models/Ticket.php");

use Dotenv\Dotenv;

$dotenv = Dotenv::createImmutable(__DIR__ . '/../');
$dotenv->load();

class Chatgpt extends Conectar
{
    public function get_respuestaia($tick_id)
    {
        $key = "mi_key_secret";
        $cipher = "aes-256-cbc";
        $iv_dec = substr(base64_decode($tick_id), 0, openssl_cipher_iv_length($cipher));
        $cifradoSinIV = substr(base64_decode($tick_id), openssl_cipher_iv_length($cipher));
        $decifrado = openssl_decrypt($cifradoSinIV, $cipher, $key, OPENSSL_RAW_DATA, $iv_dec);
        $ticket = new Ticket();
        $datos = $ticket->listar_ticket_x_id($decifrado);
        foreach ($datos as $row) {
            $tick_descrip = $row["tick_descrip"];
        }

        $apikey = $_ENV['OPENAI_API_KEY'];

        $data = [
            'model' => 'gpt-3.5-turbo',
            'messages' => [
                ['role' => 'system', 'content' => 'Eres un técnico de soporte TI.'],
                ['role' => 'user', 'content' => $tick_descrip]
            ]
        ];

        $ch = curl_init($_ENV['OPENAI_API_URL']);
        curl_setopt($ch, CURLOPT_CUSTOMREQUEST, "POST");
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_HTTPHEADER, array(
            'Content-Type: application/json',
            'Authorization: Bearer ' . $apikey
        ));

        $response = curl_exec($ch);

        if (curl_errno($ch)) {
            echo 'Error de CURL: ' . curl_error($ch);
            return null;
        }

        $responseArr = json_decode($response, true);
        if (isset($responseArr['choices'][0]['message']['content'])) {
            $responseText = $responseArr['choices'][0]['message']['content'];
            return $responseText;
        } else {
            echo "Respuesta de API inesperada: ";
            print_r($responseArr);
            return null;
        }
    }
}
