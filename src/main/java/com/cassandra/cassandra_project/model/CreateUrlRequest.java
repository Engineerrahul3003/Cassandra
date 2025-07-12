package com.cassandra.cassandra_project.model;

public class CreateUrlRequest {
    private String originalUrl;
    private String userId;
    private Integer expirationDays;

    public CreateUrlRequest() {}

    public CreateUrlRequest(String originalUrl, String userId) {
        this.originalUrl = originalUrl;
        this.userId = userId;
    }

    public String getOriginalUrl() {
        return originalUrl;
    }

    public void setOriginalUrl(String originalUrl) {
        this.originalUrl = originalUrl;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }

    public Integer getExpirationDays() {
        return expirationDays;
    }

    public void setExpirationDays(Integer expirationDays) {
        this.expirationDays = expirationDays;
    }

    @Override
    public String toString() {
        return "CreateUrlRequest{" +
                "originalUrl='" + originalUrl + '\'' +
                ", userId='" + userId + '\'' +
                ", expirationDays=" + expirationDays +
                '}';
    }
} 