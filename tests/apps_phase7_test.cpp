#include "cppmcp/apps/apps.hpp"
#include "cppmcp/apps/host/bridge.hpp"

#include <iostream>
#include <stdexcept>

namespace {
using Json=nlohmann::json;

class Actions final: public cppmcp::apps::IHostActions {
public:
 bool open_link(const std::string& u) override { return u.rfind("https://",0)==0; }
 bool send_message(const Json&) override{return true;}
 bool update_model_context(const Json&) override{return true;}
 bool request_display_mode(const std::string&) override{return true;}
 void on_size_changed(const Json&) override{}
 void log(const std::string&,const Json&) override{}
};

void require(bool v,const char* m){if(!v)throw std::runtime_error(m);}
}

int main(int argc,char**argv){
 try{
  const std::string test=argc>1?argv[1]:argv[0];
  if(test.find("appbridge_csp")!=std::string::npos){
   cppmcp::apps::UiResourceMeta m;
   m.csp.connect_domains={"https://api.example.com"};
   require(cppmcp::apps::build_csp(m).find("default-src 'none'")==0,"csp");
   require(!cppmcp::apps::validate_csp_domain("javascript:alert(1)"),"scheme");
   require(!cppmcp::apps::validate_csp_domain("https://x.example/path"),"path");
  }else if(test.find("appbridge_csp_inline_view")!=std::string::npos){
   cppmcp::apps::UiResourceMeta m;
   m.csp.connect_domains={"https://api.example.com"};
   m.csp.resource_domains={"https://cdn.example.com"};
   const auto csp=cppmcp::apps::build_csp(m);
   require(csp.find("default-src 'none'")==0,"restrictive default");
   require(csp.find("script-src 'self' 'unsafe-inline' https://cdn.example.com")!=std::string::npos,
           "inline View scripts and declared script origin");
   require(csp.find("style-src 'self' 'unsafe-inline' https://cdn.example.com")!=std::string::npos,
           "inline View styles and declared style origin");
   require(csp.find("connect-src https://api.example.com")!=std::string::npos,
           "declared connect origin");
   require(csp.find("https://undeclared.example.com")==std::string::npos,
           "undeclared external origin blocked");
  }else if(test.find("ui_meta_roundtrip")!=std::string::npos){
   cppmcp::apps::UiResourceMeta m;m.csp.resource_domains={"https://cdn.example"};
   m.permissions.clipboard_write=true;m.prefers_border=true;
   auto j=cppmcp::apps::ui_resource_meta_to_json(m);
   auto r=cppmcp::apps::ui_resource_meta_from_json(j);
   require(r.prefers_border&&r.permissions.clipboard_write,"roundtrip");
  }else if(test.find("appbridge_lifecycle")!=std::string::npos){
   cppmcp::Client client;
   cppmcp::apps::UiLaunch launch;
   launch.resource_uri="ui://demo/chart";launch.html="<html></html>";
   cppmcp::apps::InMemoryViewChannel channel;Actions actions;
   cppmcp::apps::AppBridge bridge(client,launch,channel,actions);
   bridge.start();
   channel.on_message([](const Json&){});
   require(!bridge.initialized(),"before init");
  }else{
   // Visibility, resource policy, teardown and link policy are exercised by the public API smoke.
   cppmcp::apps::ToolUiMeta t;t.resource_uri="ui://demo/chart";
   require(cppmcp::apps::tool_ui_meta_to_json(t)["visibility"].size()==2,"visibility");
  }
 }catch(const std::exception&e){std::cerr<<e.what()<<"\n";return 1;}
 return 0;
}
