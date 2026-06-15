package model;

import java.sql.Timestamp;

public class Message {

    private int messageID;
    private int senderID;
    private int receiverID;
    private String messageText;
    private Timestamp sentAt;

    public Message(){}

    public Message(int senderID,int receiverID,String messageText){
        this.senderID=senderID;
        this.receiverID=receiverID;
        this.messageText=messageText;
    }

    public int getMessageID(){
        return messageID;
    }

    public void setMessageID(int messageID){
        this.messageID=messageID;
    }

    public int getSenderID(){
        return senderID;
    }

    public void setSenderID(int senderID){
        this.senderID=senderID;
    }

    public int getReceiverID(){
        return receiverID;
    }

    public void setReceiverID(int receiverID){
        this.receiverID=receiverID;
    }

    public String getMessageText(){
        return messageText;
    }

    public void setMessageText(String messageText){
        this.messageText=messageText;
    }

    public Timestamp getSentAt(){
        return sentAt;
    }

    public void setSentAt(Timestamp sentAt){
        this.sentAt=sentAt;
    }

}