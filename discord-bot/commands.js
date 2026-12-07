"use strict";
const {SlashCommandBuilder,PermissionFlagsBits:P}=require("discord.js");
const slash=[
 new SlashCommandBuilder().setName("help").setDescription("Bellroot bot help and official links"),
 new SlashCommandBuilder().setName("play").setDescription("Play Bellroot or join an invite-only test"),
 new SlashCommandBuilder().setName("server-status").setDescription("Check the Bellroot multiplayer training server"),
 new SlashCommandBuilder().setName("roadmap").setDescription("Bellroot development plans and release updates"),
 new SlashCommandBuilder().setName("report-bug").setDescription("Post a private-format bug report to the bug channel")
  .addStringOption(o=>o.setName("summary").setDescription("Brief bug description").setRequired(true).setMaxLength(180))
  .addStringOption(o=>o.setName("steps").setDescription("Steps to reproduce").setRequired(true).setMaxLength(900)),
 new SlashCommandBuilder().setName("setup-bellroot").setDescription("Server admin: create Bellroot community channels and roles")
  .setDefaultMemberPermissions(P.Administrator)
];
module.exports={slash,body:slash.map(x=>x.toJSON())};
