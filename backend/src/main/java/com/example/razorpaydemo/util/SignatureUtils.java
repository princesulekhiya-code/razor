package com.example.razorpaydemo.util;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.apache.commons.codec.binary.Hex;

public class SignatureUtils {

    public static String calculateHMAC(String data, String key) throws Exception {
        Mac sha256 = Mac.getInstance("HmacSHA256");
        SecretKeySpec secretKey = new SecretKeySpec(key.getBytes(), "HmacSHA256");
        sha256.init(secretKey);
        return Hex.encodeHexString(sha256.doFinal(data.getBytes()));
    }
}
