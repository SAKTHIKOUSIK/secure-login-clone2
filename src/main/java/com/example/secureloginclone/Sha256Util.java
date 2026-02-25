package com.example.secureloginclone;  // YOUR MAIN PACKAGE

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

public class Sha256Util {
    
    public static String sha256(String input) {
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(input.getBytes());
            StringBuilder hexString = new StringBuilder();
            for (byte b : hash) {
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) hexString.append('0');
                hexString.append(hex);
            }
            return hexString.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException(e);
        }
    }
    
    public static String encryptPWD(String strPwd, String strSalt, int strit) {
        if (strPwd == null || strPwd.isEmpty() || strSalt == null || strSalt.isEmpty()) {
            return null;
        }
        
        String strPwdHash = sha256(strPwd);
        for (int z = 0; z < strit; z++) {
            String strMerged = strSalt + strPwdHash;
            strPwdHash = sha256(strMerged);
        }
        return strPwdHash;
    }

    public static String encryptStoredHash(String storedHash, String strSalt, int strit) {
        if (storedHash == null || storedHash.isEmpty() || strSalt == null || strSalt.isEmpty()) {
            return null;
        }
        
        String strPwdHash = storedHash;
        for (int z = 0; z < strit; z++) {
            String strMerged = strSalt + strPwdHash;
            strPwdHash = sha256(strMerged);
        }
        return strPwdHash;
    }
}
